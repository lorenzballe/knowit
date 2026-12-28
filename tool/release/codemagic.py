"""Starts a build of the app on Codemagic, and waits for how it ends.

    CODEMAGIC_API_TOKEN=... python3 tool/release/codemagic.py ios-testflight

The press of "Start new build" the owner makes by hand, from
.github/workflows/app-build.yml: the same workflows of codemagic.yaml, on
main, with everything Codemagic keeps (Apple's key, the signing). Codemagic's
API, version 3: https://codemagic.io/api/v3/schema
"""

import json
import os
import sys
import time
import urllib.error
import urllib.request

HOST = 'https://codemagic.io'
ENDED = {'finished', 'failed', 'canceled', 'timeout', 'skipped'}


class Refused(Exception):
    """What Codemagic answered instead of what was asked, in words."""


def ask(path, body=None, host=None, token=None):
    """What Codemagic answers at `path`; with `body`, to a POST of it."""
    request = urllib.request.Request(
        (host or HOST) + '/api/v3' + path,
        data=None if body is None else json.dumps(body).encode(),
        headers={
            'x-auth-token': token or os.environ['CODEMAGIC_API_TOKEN'].strip(),
            'content-type': 'application/json',
            'user-agent': 'app-build',
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=60) as answer:
            return json.load(answer)
    except urllib.error.HTTPError as error:
        try:
            said = json.load(error).get('detail', '')
        except (ValueError, AttributeError):
            said = ''
        raise Refused(f'HTTP {error.code}: {said or error.reason}') from None


def same(url, repository):
    """Whether `url`, in any of git's forms, is GitHub's `owner/name`."""
    plain = url.lower().removesuffix('/').removesuffix('.git').replace(':', '/')
    return plain.endswith('/' + repository.lower())


def app_of(repository, ask=ask):
    """The id of the app Codemagic builds from `repository`."""
    page = 1
    while True:
        list_ = ask(f'/user/apps?page={page}&page_size=100')
        for app in list_['data']:
            if app['archived']:
                continue
            if same(ask(f'/apps/{app["id"]}')['data']['repository']['url'], repository):
                return app['id']
        if page >= list_['total_pages']:
            raise Refused(f'no app of {repository} among those this key can see')
        page += 1


def run(workflow, repository, branch='main', ask=ask, wait=time.sleep, every=60):
    """Starts `workflow` and follows it: the build's last word, once it ends."""
    app = app_of(repository, ask)
    build = ask(f'/apps/{app}/builds', {'workflow_id': workflow, 'branch': branch})['data']['id']
    print(f'Started: {HOST}/app/{app}/build/{build}', flush=True)
    before, lost = None, 0
    while True:
        try:
            now = ask(f'/builds/{build}')['data']
            lost = 0
        except (Refused, OSError) as error:
            # A build goes on whether or not it can be asked about.
            lost += 1
            if lost >= 10:
                raise
            print(f'Not told how it goes ({error}); asking again.', flush=True)
            wait(every)
            continue
        if now['status'] != before:
            before = now['status']
            print(before, flush=True)
        if before in ENDED:
            return now
        wait(every)


def main():
    if not os.environ.get('CODEMAGIC_API_TOKEN', '').strip():
        sys.exit('CODEMAGIC_API_TOKEN is not set: Codemagic, Account settings, API token; '
                 'then GitHub, Settings, Secrets and variables, Actions.')
    try:
        build = run(sys.argv[1], os.environ.get('GITHUB_REPOSITORY', 'lorenzballe/knowit'))
    except Refused as error:
        sys.exit(f'Codemagic said no. {error}')
    if build['status'] != 'finished':
        sys.exit(f'The build ended {build["status"]}: {build.get("failure_message") or "no reason given"}')
    print(f'Build {build["index"]} is done.')


if __name__ == '__main__':
    main()

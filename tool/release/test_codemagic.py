"""The build is started once, on the right app, and followed to its end."""

import contextlib
import io
import unittest

from codemagic import Refused, app_of, run, same

HERE = 'lorenzballe/knowit'


class Codemagic:
    """A Codemagic that has two apps and builds one of them."""

    def __init__(self, states, fails=0):
        self.states, self.fails, self.started = list(states), fails, []

    def __call__(self, path, body=None):
        if path.startswith('/user/apps'):
            page = int(path.split('page=')[1].split('&')[0])
            apps = [[{'id': 'old', 'archived': True}, {'id': 'other', 'archived': False}],
                    [{'id': 'ours', 'archived': False}]]
            return {'data': apps[page - 1], 'total_pages': 2}
        if path == '/apps/other':
            return {'data': {'repository': {'url': 'https://github.com/someone/not-knowit'}}}
        if path == '/apps/ours':
            return {'data': {'repository': {'url': 'git@github.com:lorenzballe/knowit.git'}}}
        if path == '/apps/ours/builds':
            self.started.append(body)
            return {'data': {'id': 'b1'}}
        if path == '/builds/b1':
            if self.fails:
                self.fails -= 1
                raise Refused('HTTP 502: Bad Gateway')
            state = self.states.pop(0) if len(self.states) > 1 else self.states[0]
            return {'data': {'status': state, 'index': 56, 'failure_message': None}}
        raise AssertionError(path)


def quietly(*args, **named):
    with contextlib.redirect_stdout(io.StringIO()) as said:
        return run(*args, wait=lambda _: None, **named), said.getvalue()


class Builds(unittest.TestCase):
    def test_a_repository_is_known_in_any_form(self):
        for url in ('https://github.com/lorenzballe/knowit', 'https://github.com/Lorenzballe/Knowit.git',
                    'git@github.com:lorenzballe/knowit.git', 'ssh://git@github.com/lorenzballe/knowit/'):
            self.assertTrue(same(url, HERE), url)
        for url in ('https://github.com/lorenzballe/knowit-site', 'https://github.com/x/not-knowit'):
            self.assertFalse(same(url, HERE), url)

    def test_the_app_is_the_one_of_this_repository(self):
        self.assertEqual(app_of(HERE, Codemagic(['finished'])), 'ours')
        with self.assertRaises(Refused):
            app_of('lorenzballe/elsewhere', Codemagic(['finished']))

    def test_one_build_is_started_and_followed_to_its_end(self):
        there = Codemagic(['queued', 'building', 'building', 'publishing', 'finished'], fails=2)
        build, said = quietly('ios-testflight', HERE, ask=there)
        self.assertEqual(build['status'], 'finished')
        self.assertEqual(there.started, [{'workflow_id': 'ios-testflight', 'branch': 'main'}])
        self.assertEqual(said.count('building'), 1)

    def test_a_build_that_fails_says_so(self):
        build, _ = quietly('ios-testflight', HERE, ask=Codemagic(['building', 'failed']))
        self.assertEqual(build['status'], 'failed')

    def test_it_gives_up_when_codemagic_never_answers(self):
        there = Codemagic(['building'], fails=99)
        with self.assertRaises(Refused):
            quietly('ios-testflight', HERE, ask=there)
        self.assertEqual(len(there.started), 1)


if __name__ == '__main__':
    unittest.main()

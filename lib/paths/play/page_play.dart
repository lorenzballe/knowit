import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../remote/page_answers.dart';
import '../../remote/remote_messages.dart' show MessageAction;
import '../../remote/remote_pages.dart';
import '../../screens/remote_page_screen.dart' show pageReaderOf;
import '../../theme.dart';
import '../../widgets/remote_action.dart';
import '../../widgets/web/page_messages.dart';
import '../../widgets/web/web_surface_view.dart';
import '../acts.dart';
import 'stage.dart';

/// A step that is a page of ours: the page fills the room under the bar, says
/// how many of its things are behind the reader (`at`) and when it is over
/// (`done`), and only then is there the way on, at the foot every step has,
/// or on the page itself where it draws its own. Its colour is the whole
/// screen's (`ground`), behind the bar and to the edges.
class PagePlay extends StatefulWidget {
  const PagePlay({super.key, required this.act, required this.stage});

  final PageAct act;
  final ActStage stage;

  /// The colour [page] stands on before it has said another.
  static Color? groundOf(RemotePage? page, {required bool dark}) =>
      dark ? page?.dark : page?.light;

  @override
  State<PagePlay> createState() => _PagePlayState();
}

class _PagePlayState extends State<PagePlay> {
  late final PageReader _reader = pageReaderOf(widget.stage.app);
  bool _done = false, _foot = false, _painted = false;

  @override
  void initState() {
    super.initState();
    // Here before it was: asked for again, as the reader is waiting for it.
    if (RemotePages.ready(widget.act.page) == null) RemotePages.fetch();
  }

  /// The screen takes the page's own colour as the page comes, not after it.
  void _paint(RemotePage page) {
    if (_painted) return;
    _painted = true;
    final Color? own = PagePlay.groundOf(page, dark: context.p.isDark);
    if (own == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.stage.ground.value ??= (colour: own, turn: Duration.zero);
      }
    });
  }

  void _heard(PageMessage message) {
    switch (message) {
      case PageGround(:final colour, :final turn):
        widget.stage.ground.value = colour == null
            ? null
            : (colour: colour, turn: turn);
      case PageAt(:final at):
        if (!_done) widget.stage.at(at.clamp(0, widget.act.count));
      case PageDone(:final right, :final foot):
        if (!_done) {
          setState(() {
            _done = true;
            _foot = foot;
          });
        }
        widget.stage.done(right?.clamp(0, widget.act.count));
      case PageClose():
        if (_done) widget.stage.leave();
      case PageGo(:final action):
        final MessageAction? a = MessageAction.parse(action);
        if (a != null) {
          runAction(
            context,
            widget.stage.app,
            a,
            from: 'step ${widget.act.id}',
          );
        }
      case PageKeep(:final value):
        RemotePages.keep(widget.act.page, value);
      case PageAsks():
        answerPage(
          widget.stage.app,
          context.l10n,
          message,
          page: RemotePages.ready(widget.act.page),
        );
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: RemotePages.landed,
    builder: (context, _, _) {
      final RemotePage? page = RemotePages.ready(widget.act.page);
      if (page == null) {
        return Center(
          child: SizedBox.square(
            dimension: 26,
            child: CircularProgressIndicator(
              key: const ValueKey('page-waiting'),
              strokeWidth: 2.4,
              color: context.p.inkFaint,
            ),
          ),
        );
      }
      _paint(page);
      final Color ground =
          PagePlay.groundOf(page, dark: context.p.isDark) ?? context.p.surface;
      return Column(
        children: [
          Expanded(
            child: KitPageView(
              key: ValueKey('page-${page.id}'),
              html: RemotePages.html(page)!,
              whole: true,
              ground: ground,
              place: 'step',
              colour: widget.stage.look.colour,
              onColour: widget.stage.look.ink,
              reader: _reader,
              kept: RemotePages.keptBy(page.id),
              onMessage: _heard,
            ),
          ),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? const Duration(milliseconds: 1)
                : const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _foot
                ? Pad(
                    padding: const EdgeInsets.symmetric(horizontal: kActPad),
                    child: ActFoot(
                      text: '',
                      next: context.l10n.pathContinue,
                      colour: widget.stage.look.colour,
                      ink: widget.stage.look.ink,
                      onNext: widget.stage.leave,
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      );
    },
  );
}

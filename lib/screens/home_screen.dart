import 'dart:async';
import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_model.dart';
import '../data/clarity.dart';
import '../data/example.dart';
import '../data/help.dart';
import '../data/lawyers.dart';
import '../data/lejit_mediator.dart';
import '../data/mediator.dart';
import '../widgets/look.dart';
import '../widgets/stillness.dart';
import '../widgets/water.dart';
import '../words.dart';
import 'booking_view.dart';
import 'court_view.dart';
import 'done_view.dart';
import 'lawyers_view.dart';
import 'listening_view.dart';
import 'mine_view.dart';
import 'notice_view.dart';
import 'opinion_view.dart';
import 'settlement_view.dart';
import 'sign_in_view.dart';
import 'tell_view.dart';
import 'working_view.dart';

enum _Stage {
  tell,
  listening,
  working,
  settled,
  lawyers,
  signIn,
  booking,
  booked,
  notice,
  opinion,
  court,
  mine;

  /// Words straight on the water. Every other page is a sheet that rises from
  /// it.
  bool get onWater => this == listening || this == working || this == booked;
}

/// Something the AI is working on: what to say meanwhile, and what to do.
typedef _Job = ({
  String Function(Words) title,
  String Function(Words) found,
  List<String> Function(Words) lines,

  /// How long each line shows before the next.
  Duration pace,

  /// Gets the answer. What it returns puts the answer on screen.
  Future<VoidCallback> Function() run,
});

/// The whole app is one place: a pool of water. The three steps rise out of
/// it, so nobody has to find their way between screens.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.model});

  final AppModel model;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _story = TextEditingController();
  final _loudness = ValueNotifier<double>(0);
  _Stage _stage = _Stage.tell;
  Kind _kind = Kind.civil;
  String _state = Words.states.keys.first;

  /// Shown in place of the sentence under the question.
  String Function(Words)? _notice;

  /// The pages under this one, so back always goes where the person came from.
  final _under = <_Stage>[];

  /// New for each page, since the old one may still be sinking.
  var _page = GlobalKey();

  // Working.
  late _Job _job;
  Timer? _next;
  int _step = 0;
  bool _found = false;
  Trouble? _trouble;

  /// Goes up when a request is started or given up, so a late answer to an old
  /// one is ignored.
  int _request = 0;

  Suggestion? _suggestion;
  double _settledAt = 0;

  /// The settlement that came from what is in the box now.
  String? _saidFor;

  // The other ways on.
  bool _looking = false;
  VoidCallback? _afterSignIn;
  BookingDraft? _draft;
  bool _booking = false;
  Opinion? _opinion;
  String? _opinionFor;

  AppModel get _model => widget.model;
  Words get _words => _model.words;
  Mine get _mine => _model.mine;
  LegalHelp get _help => _model.help!;

  /// Turns to another page. [over] keeps this one underneath, to come back to.
  void _go(_Stage to, {bool over = false}) => setState(() {
    if (over) _under.add(_stage);
    _stage = to;
    _page = GlobalKey();
    _looking = false;
  });

  /// Back to the page underneath, or to the start.
  void _close() => _go(_under.isEmpty ? _Stage.tell : _under.removeLast());

  @override
  void initState() {
    super.initState();
    _story.addListener(_changed);
  }

  @override
  void dispose() {
    _next?.cancel();
    if (_stage == _Stage.listening) _model.listener.stop();
    _story.dispose();
    _loudness.dispose();
    super.dispose();
  }

  String _seen = '';
  void _changed() {
    if (_story.text == _seen) return;
    _seen = _story.text;
    setState(() => _notice = null);
  }

  void _write(String text) => _story.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  // Speaking.

  Future<void> _listen() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (Example.isStory(_story.text)) _story.clear();
    final before = _story.text.trimRight();
    _notice = null;
    _go(_Stage.listening);
    await _model.listener.start(
      malayalam: _words.ml,
      onLoudness: (level) {
        if (mounted) _loudness.value = level;
      },
      onWords: (heard) {
        if (!mounted) return;
        final all = before.isEmpty ? heard : '$before $heard';
        _write(all.length > maxStory ? all.substring(0, maxStory) : all);
      },
      onEnd: (problem) {
        if (!mounted) return;
        _loudness.value = 0;
        _notice = problem == null ? null : (w) => w.voice(problem);
        _go(_Stage.tell);
      },
    );
  }

  // Asking the AI.

  void _suggest() {
    final notice = switch (clarityOf(_story.text)) {
      Clarity.unclear => (Words w) => w.unclear,
      Clarity.tooShort => (Words w) => w.tooShort,
      Clarity.enough => null,
    };
    if (notice != null) {
      HapticFeedback.lightImpact();
      return setState(() => _notice = notice);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    _work();
  }

  void _work() {
    final dispute = Dispute(
      story: _story.text,
      kind: _kind,
      state: _state,
      malayalam: _words.ml,
    );
    final example = Example.isStory(dispute.story);
    _under.clear();
    _start((
      title: (w) => w.finding,
      found: (w) => w.found,
      lines: (w) => w.work,
      pace: Duration(milliseconds: example ? 1000 : 4000),
      run: () async {
        final Suggestion suggestion;
        if (example) {
          await Future<void>.delayed(const Duration(milliseconds: 3200));
          suggestion = Example.answer(ml: dispute.malayalam);
        } else {
          suggestion = (await _model.mediator.settle(dispute)).about(dispute);
        }
        // Kept at once, even if they leave before it shows.
        if (!example) _model.keep(suggestion);
        return () {
          _saidFor = suggestion.id;
          _show(suggestion);
        };
      },
    ));
  }

  /// Works on [job] where the page is now, and says when it is done.
  Future<void> _start(_Job job) async {
    final request = ++_request;
    bool old() => !mounted || request != _request;
    _job = job;
    _step = 0;
    _found = false;
    _trouble = null;
    _go(_Stage.working);
    // The services don't report progress. These are their real stages, in
    // order, and the last one stays open until the answer is here.
    _next?.cancel();
    _next = Timer.periodic(job.pace, (t) {
      setState(() => _step++);
      if (_step >= 2) t.cancel();
    });
    try {
      final show = await job.run();
      if (old()) return;
      _next?.cancel();
      // Let the two sides meet before showing the answer.
      unawaited(HapticFeedback.mediumImpact());
      setState(() {
        _step = 3;
        _found = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (!old()) show();
    } on MediatorException catch (e) {
      if (!old()) _failed(e.trouble);
    } on HelpException catch (e) {
      if (old()) return;
      _failed(
        e.trouble == HelpTrouble.offline ? Trouble.offline : Trouble.service,
      );
    }
  }

  void _failed(Trouble trouble) {
    _next?.cancel();
    setState(() => _trouble = trouble);
  }

  void _show(Suggestion suggestion) {
    _suggestion = suggestion;
    _settledAt = 0;
    _go(_Stage.settled);
  }

  void _back() {
    if (_stage == _Stage.listening) {
      _model.listener.stop();
      return;
    }
    final page = _page.currentState;
    if (page is StepsBack && (page as StepsBack).goBack()) return;
    _request++;
    _next?.cancel();
    if (_stage == _Stage.signIn) _afterSignIn = null;
    _close();
  }

  // The other ways on.

  /// Asks for a number first, if there is none yet, then goes on by itself.
  void _signedIn(VoidCallback then) {
    if (_mine.person != null) return then();
    _afterSignIn = then;
    _go(_Stage.signIn, over: true);
  }

  void _entered(Person person) {
    _model.change((mine) => mine.person = person);
    final then = _afterSignIn;
    _afterSignIn = null;
    _close();
    then?.call();
  }

  void _take(Way way) {
    switch (way) {
      case Way.lawyer:
        _go(_Stage.lawyers, over: true);
      case Way.notice:
        _signedIn(_writeNotice);
      case Way.law:
        _signedIn(_explain);
      case Way.court:
        _signedIn(() => _go(_Stage.court, over: true));
    }
  }

  /// The dispute as they told it themself, if we still have it.
  String _saidAbout(Suggestion about) => about.isExample
      ? Example.story(ml: about.malayalam)
      : about.id == _saidFor
      ? _story.text.trim()
      : '';

  void _writeNotice() {
    final about = _suggestion!;
    // Written once for each settlement, so their own changes are never lost.
    if (_mine.notice != null && _mine.noticeFor == about.id) {
      return _go(_Stage.notice, over: true);
    }
    _under.add(_stage);
    _start((
      title: (w) => w.writingNotice,
      found: (w) => w.noticeReady,
      lines: (w) => w.noticeWork,
      pace: const Duration(milliseconds: 1200),
      run: () async {
        final notice = await _help.writeNotice(
          about,
          said: _saidAbout(about),
          by: _mine.person!,
        );
        return () {
          _model.change(
            (mine) => mine
              ..notice = notice
              ..noticeFor = about.id,
          );
          _go(_Stage.notice);
        };
      },
    ));
  }

  void _explain() {
    final about = _suggestion!;
    if (_opinion != null && _opinionFor == about.id) {
      return _go(_Stage.opinion, over: true);
    }
    _under.add(_stage);
    _start((
      title: (w) => w.readingLaw,
      found: (w) => w.found,
      lines: (w) => w.lawWork,
      pace: const Duration(milliseconds: 1200),
      run: () async {
        final opinion = await _help.explain(about);
        return () {
          _opinion = opinion;
          _opinionFor = about.id;
          _go(_Stage.opinion);
        };
      },
    ));
  }

  void _choose(Lawyer lawyer) {
    // From a saved notice there may be no settlement open.
    final about = _suggestion ?? _model.last;
    final said = about == null ? '' : _saidAbout(about);
    _draft = BookingDraft(
      lawyer: lawyer,
      note: said.isEmpty ? about?.summary ?? '' : said,
      age: _mine.age,
      gender: _mine.gender,
    );
    _go(_Stage.booking, over: true);
  }

  Future<void> _askForVisit() async {
    final draft = _draft!;
    if (_booking) return;
    setState(() => _booking = true);
    try {
      final id = await _help.askForVisit(
        VisitRequest(
          lawyer: draft.lawyer,
          when: draft.when!,
          note: draft.note.trim(),
          age: draft.age!,
          gender: draft.gender!,
          by: _mine.person!,
        ),
      );
      if (!mounted) return;
      _booking = false;
      _model.change(
        (mine) => mine
          ..age = draft.age
          ..gender = draft.gender
          ..visit = Visit(
            lawyer: draft.lawyer.name,
            city: draft.lawyer.city,
            when: draft.when!,
            id: id,
          ),
      );
      // They may have left the page meanwhile. It is under "my things" then.
      if (_draft != draft || _stage != _Stage.booking) return;
      unawaited(HapticFeedback.mediumImpact());
      // From here, back leads past the lawyers.
      _under.remove(_Stage.lawyers);
      _go(_Stage.booked);
    } on HelpException catch (e) {
      if (!mounted) return;
      setState(() => _booking = false);
      if (e.trouble == HelpTrouble.signedOut && _stage == _Stage.booking) {
        // It ran out. Sign in again, and the same request goes on by itself.
        _model.change((mine) => mine.person = null);
        return _signedIn(_askForVisit);
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_words.helpTrouble(e.trouble))));
    }
  }

  // The water.

  /// How much water shows above the form: whatever the form leaves over.
  double _tellWater(Size size, EdgeInsets edges) =>
      (size.height - 462 - edges.bottom).clamp(
        edges.top + 200,
        max(420.0, size.height * 0.5),
      );

  double _settledWater(EdgeInsets edges) => edges.top + 222;

  Pose _pose(Size size, EdgeInsets edges) {
    switch (_stage) {
      case _Stage.tell:
        final y = edges.top + (_tellWater(size, edges) - edges.top) * 0.36;
        return Pose(
          you: Offset(0.25, y),
          them: Offset(0.76, y + 14),
          reach: 0.4,
        );
      case _Stage.listening:
        final y = size.height * 0.27;
        return Pose(
          you: Offset(0.5, y),
          them: Offset(1.22, y + 90),
          reach: 0.56,
          liveliness: 1.3,
        );
      case _Stage.working:
        // Above the words, which start higher on a short phone.
        final y = (size.height * 0.3).clamp(
          0.0,
          (size.height - WorkingView.wordsHeight) * 0.62,
        );
        if (_found) {
          return Pose(
            you: Offset(0.5, y),
            them: Offset(0.5, y),
            reach: 0.62,
            merged: 1,
            liveliness: 1.6,
          );
        }
        final near = _trouble != null ? 0.0 : (_step + 1) * 0.045;
        return Pose(
          you: Offset(0.22 + near, y),
          them: Offset(0.78 - near, y + 14),
          reach: 0.44,
          liveliness: _trouble != null ? 0.6 : 1.5,
        );
      case _Stage.settled:
        return Pose(
          you: Offset(0.8, edges.top + 58),
          them: Offset(0.8, edges.top + 58),
          reach: 0.5,
          merged: 1,
          liveliness: 0.7,
        );
      case _Stage.lawyers:
        // The other person is out of the picture. The ripples go out from the
        // one who is looking, further and faster until somebody is found.
        return Pose(
          you: Offset(0.74, edges.top + 74),
          them: Offset(2.4, edges.top + 74),
          reach: _looking ? 0.74 : 0.5,
          liveliness: _looking ? 2.2 : 0.7,
        );
      case _Stage.signIn || _Stage.booking || _Stage.mine:
        // Only the person themself.
        return Pose(
          you: Offset(0.8, edges.top + 66),
          them: Offset(2.2, edges.top + 66),
          reach: 0.46,
          liveliness: _booking ? 2.2 : 0.7,
        );
      case _Stage.booked:
        // Two people about to meet.
        final y = size.height * 0.23;
        return Pose(
          you: Offset(0.4, y),
          them: Offset(0.6, y),
          reach: 0.46,
          merged: 0.75,
          liveliness: 1.2,
        );
      case _Stage.notice:
        // A letter on its way from one to the other.
        return Pose(
          you: Offset(0.56, edges.top + 62),
          them: Offset(0.94, edges.top + 78),
          reach: 0.36,
          liveliness: 0.8,
        );
      case _Stage.opinion || _Stage.court:
        // The law is there for both.
        return Pose(
          you: Offset(0.8, edges.top + 62),
          them: Offset(0.8, edges.top + 62),
          reach: _looking ? 0.7 : 0.48,
          merged: 1,
          liveliness: _looking ? 2.2 : 0.7,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // With the keyboard up the page is shorter, but the water stays put.
    final size = media.size, edges = media.viewPadding;
    final still = prefersStillness(context);
    return PopScope(
      canPop: _stage == _Stage.tell,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: const Color(0xFF0D362C),
          body: Stack(
            children: [
              Positioned.fill(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: size.height,
                  maxHeight: size.height,
                  child: Water(pose: _pose(size, edges), voice: _loudness),
                ),
              ),
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: still ? 0 : 620),
                  reverseDuration: Duration(milliseconds: still ? 0 : 420),
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.expand,
                    children: [...previous, ?current],
                  ),
                  transitionBuilder: _rise,
                  child: _view(size, edges),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Sheets rise out of the water and sink back. Words on the water fade.
  Widget _rise(Widget child, Animation<double> animation) {
    final key = child.key;
    final sheet = key is ValueKey<_Stage> && !key.value.onWater;
    if (!sheet) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: const Interval(0.45, 1),
        ),
        child: child,
      );
    }
    return SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        ),
      ),
      child: child,
    );
  }

  Widget _view(Size size, EdgeInsets edges) =>
      KeyedSubtree(key: ValueKey(_stage), child: _content(size, edges));

  Widget _content(Size size, EdgeInsets edges) {
    final water = _settledWater(edges), help = _model.help;
    bool sample(Part part) => help!.isSample(part, lawyer: _draft?.lawyer);
    switch (_stage) {
      case _Stage.tell:
        final any = _model.last != null || !_mine.isEmpty;
        return TellView(
          key: _page,
          words: _words,
          story: _story,
          kind: _kind,
          place: _state,
          notice: _notice?.call(_words),
          waterHeight: _tellWater(size, edges),
          onLanguage: (ml) {
            final example = Example.isStory(_story.text);
            _model.useMalayalam(ml);
            if (example) _write(Example.story(ml: ml));
          },
          onMine: any ? () => _go(_Stage.mine, over: true) : null,
          onSpeak: _listen,
          onExample: () => _write(Example.story(ml: _words.ml)),
          onKind: (kind) {
            HapticFeedback.selectionClick();
            setState(() {
              _kind = kind;
              _notice = null;
            });
          },
          onPlace: (place) => setState(() => _state = place),
          onSuggest: _suggest,
        );
      case _Stage.listening:
        return ListeningView(
          key: _page,
          words: _words,
          story: _story,
          onDone: _model.listener.stop,
        );
      case _Stage.working:
        return WorkingView(
          key: _page,
          words: _words,
          title: _job.title(_words),
          foundTitle: _job.found(_words),
          lines: _job.lines(_words),
          step: _step,
          found: _found,
          trouble: _trouble,
          onRetry: () => _start(_job),
          onBack: _back,
        );
      case _Stage.settled:
        return SettlementView(
          key: _page,
          words: _words,
          suggestion: _suggestion!,
          waterHeight: water,
          onBack: _back,
          onDelete: () {
            _model.forget();
            _back();
          },
          startAt: _settledAt,
          canChange: _under.isEmpty,
          ways: help == null ? const [Way.lawyer] : Way.values,
          onWay: (way, scrolled) {
            _settledAt = scrolled;
            _take(way);
          },
        );
      case _Stage.lawyers:
        final about = _suggestion ?? _model.last;
        return LawyersView(
          key: _page,
          words: _words,
          finder: _model.lawyers,
          kind: about?.kind ?? Kind.civil,
          inKerala: (about?.state ?? _state) == Words.states.keys.first,
          place: _model.place,
          waterHeight: water,
          onPlace: _model.lookIn,
          onLooking: _look,
          onBack: _back,
          onChosen: help == null ? null : _choose,
        );
      case _Stage.signIn:
        return SignInView(
          key: _page,
          words: _words,
          help: help!,
          waterHeight: water,
          onDone: _entered,
          onBack: _back,
        );
      case _Stage.booking:
        return BookingView(
          key: _page,
          words: _words,
          draft: _draft!,
          busy: _booking,
          sample: sample(Part.visit),
          waterHeight: water,
          onAsk: () => _signedIn(_askForVisit),
          onBack: _back,
        );
      case _Stage.booked:
        return DoneView(
          key: _page,
          words: _words,
          visit: _mine.visit!,
          sample: _mine.visit!.id == null,
          onDone: _back,
        );
      case _Stage.notice:
        return NoticeView(
          key: _page,
          words: _words,
          notice: _mine.notice!,
          sample: sample(Part.notice),
          waterHeight: water,
          onChanged: (text) => _model.change((mine) => mine.notice = text),
          onLawyer: () => _go(_Stage.lawyers, over: true),
          onBack: _back,
        );
      case _Stage.opinion:
        return OpinionView(
          key: _page,
          words: _words,
          opinion: _opinion!,
          sample: sample(Part.opinion),
          waterHeight: water,
          onNotice: _writeNotice,
          onBack: _back,
        );
      case _Stage.court:
        return CourtView(
          key: _page,
          words: _words,
          help: help!,
          saved: _mine.court,
          remind: _mine.remind,
          waterHeight: water,
          onFound: (court) => _model.change((mine) => mine.court = court),
          onRemind: (on) => _model.change((mine) => mine.remind = on),
          onLooking: _look,
          onBack: _back,
        );
      case _Stage.mine:
        return MineView(
          key: _page,
          model: _model,
          waterHeight: water,
          onSettlement: () {
            _suggestion = _model.last;
            _settledAt = 0;
            _go(_Stage.settled, over: true);
          },
          onNotice: () => _go(_Stage.notice, over: true),
          onCourt: () => _go(_Stage.court, over: true),
          onSignIn: () => _signedIn(() {}),
          onOpen: _askAboutVisit,
          onSignOut: () {
            unawaited(_help.signOut());
            _model.change((mine) => mine.person = null);
          },
          onForget: () {
            unawaited(help?.signOut());
            _model.forgetEverything();
            _story.clear();
            _suggestion = null;
            _opinion = null;
            _draft = null;
            _under.clear();
            _go(_Stage.tell);
          },
          onBack: _back,
        );
    }
  }

  /// Quietly finds out whether the lawyer has agreed. If it can't, what we knew
  /// stays.
  Future<void> _askAboutVisit() async {
    final visit = _mine.visit, id = visit?.id;
    if (visit == null || id == null || _mine.person == null) return;
    try {
      final state = await _help.visitState(id);
      if (!mounted || state == null || _mine.visit != visit) return;
      if (state == visit.state) return;
      _model.change((mine) => mine.visit = visit.answered(state));
      setState(() {});
    } on HelpException {
      // Next time.
    }
  }

  void _look(bool looking) {
    if (mounted) setState(() => _looking = looking);
  }
}

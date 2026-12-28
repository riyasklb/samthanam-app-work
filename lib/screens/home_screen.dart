import 'dart:async';
import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_model.dart';
import '../data/clarity.dart';
import '../data/example.dart';
import '../data/lejit_mediator.dart';
import '../data/mediator.dart';
import '../widgets/stillness.dart';
import '../widgets/water.dart';
import '../words.dart';
import 'listening_view.dart';
import 'settlement_view.dart';
import 'tell_view.dart';
import 'working_view.dart';

enum _Stage { tell, listening, working, settled }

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

  // Working.
  Timer? _next;
  int _step = 0;
  bool _found = false;
  Trouble? _trouble;

  /// Goes up when a request is started or given up, so a late answer to an old
  /// one is ignored.
  int _request = 0;

  Suggestion? _suggestion;

  AppModel get _model => widget.model;
  Words get _words => _model.words;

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
    setState(() {
      _stage = _Stage.listening;
      _notice = null;
    });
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
        setState(() {
          _stage = _Stage.tell;
          _notice = problem == null ? null : (w) => w.voice(problem);
        });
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

  Future<void> _work() async {
    final dispute = Dispute(
      story: _story.text,
      kind: _kind,
      state: _state,
      malayalam: _words.ml,
    );
    final example = Example.isStory(dispute.story);
    final request = ++_request;
    bool old() => !mounted || request != _request;
    setState(() {
      _stage = _Stage.working;
      _step = 0;
      _found = false;
      _trouble = null;
    });
    // The service doesn't report progress. These are its real stages, in
    // order, and the last one stays open until the answer is here.
    _next?.cancel();
    _next = Timer.periodic(Duration(milliseconds: example ? 1000 : 4000), (t) {
      setState(() => _step++);
      if (_step >= 2) t.cancel();
    });
    try {
      final Suggestion suggestion;
      if (example) {
        await Future<void>.delayed(const Duration(milliseconds: 3200));
        suggestion = Example.answer(ml: dispute.malayalam);
      } else {
        suggestion = await _model.mediator.settle(dispute);
      }
      if (old()) return;
      if (!example) _model.keep(suggestion);
      _next?.cancel();
      // Let the two sides meet before showing the answer.
      unawaited(HapticFeedback.mediumImpact());
      setState(() {
        _step = 3;
        _found = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (old()) return;
      _show(suggestion);
    } on MediatorException catch (e) {
      if (old()) return;
      _next?.cancel();
      setState(() => _trouble = e.trouble);
    }
  }

  void _show(Suggestion suggestion) => setState(() {
    _suggestion = suggestion;
    _stage = _Stage.settled;
  });

  void _back() {
    if (_stage == _Stage.listening) {
      _model.listener.stop();
      return;
    }
    _request++;
    _next?.cancel();
    setState(() => _stage = _Stage.tell);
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
    final sheet =
        child.key == const ValueKey(_Stage.tell) ||
        child.key == const ValueKey(_Stage.settled);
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

  Widget _view(Size size, EdgeInsets edges) {
    final key = ValueKey(_stage);
    switch (_stage) {
      case _Stage.tell:
        return TellView(
          key: key,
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
          onLast: _model.last == null ? null : () => _show(_model.last!),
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
          key: key,
          words: _words,
          story: _story,
          onDone: _model.listener.stop,
        );
      case _Stage.working:
        return WorkingView(
          key: key,
          words: _words,
          step: _step,
          found: _found,
          trouble: _trouble,
          onRetry: _work,
          onBack: _back,
        );
      case _Stage.settled:
        return SettlementView(
          key: key,
          words: _words,
          suggestion: _suggestion!,
          waterHeight: _settledWater(edges),
          onBack: _back,
          onDelete: () {
            _model.forget();
            _back();
          },
        );
    }
  }
}

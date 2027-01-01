import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/help.dart';
import '../theme.dart';
import '../widgets/look.dart';
import '../widgets/sheet.dart';
import '../words.dart';

enum _Ask { number, name, code }

/// Signing in with a mobile number. It comes only when something needs it, and
/// leads straight back there.
class SignInView extends StatefulWidget {
  const SignInView({
    super.key,
    required this.words,
    required this.help,
    required this.waterHeight,
    required this.onDone,
    required this.onBack,
  });

  final Words words;
  final LegalHelp help;
  final double waterHeight;
  final ValueChanged<Person> onDone;
  final VoidCallback onBack;

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> implements StepsBack {
  final _scroll = ScrollController();
  final _number = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _code = TextEditingController();
  _Ask _ask = _Ask.number;
  bool _busy = false;

  /// Shown at the box that needs it.
  String Function(Words)? _wrong;

  /// Asked for a name, so "send again" must join again.
  bool _isNew = false;

  /// The number the last code went to. Lejit sends one code each half minute,
  /// so coming back to the same number shows the code page again.
  String? _sentTo;

  Timer? _tick;
  int _wait = 0;

  Words get _w => widget.words;
  Person get _person => Person(
    mobile: _number.text,
    first: _first.text.trim(),
    last: _last.text.trim(),
  );

  @override
  void dispose() {
    _tick?.cancel();
    _scroll.dispose();
    for (final box in [_number, _first, _last, _code]) {
      box.dispose();
    }
    super.dispose();
  }

  @override
  bool goBack() {
    if (_ask == _Ask.number) return false;
    setState(() {
      _ask = _Ask.number;
      _wrong = null;
      _busy = false;
      _code.clear();
    });
    return true;
  }

  void _say(String Function(Words) wrong) {
    HapticFeedback.lightImpact();
    setState(() => _wrong = wrong);
  }

  /// Runs one request, and says what went wrong at the box itself.
  Future<void> _try(Future<void> Function() work) async {
    if (_busy) return;
    final ask = _ask;
    setState(() {
      _busy = true;
      _wrong = null;
    });
    try {
      await work();
    } on HelpException catch (e) {
      if (!mounted || _ask != ask) return;
      if (e.trouble == HelpTrouble.wrongCode) _code.clear();
      _say((w) => w.helpTrouble(e.trouble));
    }
    if (mounted) setState(() => _busy = false);
  }

  void _sendCode() {
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(_number.text)) {
      return _say((w) => w.wrongNumber);
    }
    if (_sentTo == _number.text && _wait > 0) return _showCode();
    _try(() async {
      final known = await widget.help.sendCode(_number.text);
      if (!mounted || _ask != _Ask.number) return;
      _isNew = !known;
      known ? _askCode() : setState(() => _ask = _Ask.name);
    });
  }

  void _join() {
    if (_first.text.trim().isEmpty || _last.text.trim().isEmpty) {
      return _say((w) => w.needName);
    }
    _try(() async {
      await widget.help.join(_person);
      if (mounted && _ask == _Ask.name) _askCode();
    });
  }

  void _showCode() {
    _code.clear();
    setState(() {
      _ask = _Ask.code;
      _wrong = null;
    });
  }

  void _askCode() {
    _showCode();
    _sentTo = _number.text;
    _wait = 30;
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _wait--);
      if (_wait <= 0) t.cancel();
    });
  }

  void _again() => _try(() async {
    _isNew
        ? await widget.help.join(_person)
        : await widget.help.sendCode(_number.text);
    if (mounted && _ask == _Ask.code) _askCode();
  });

  void _enter() {
    if (_code.text.length != 6) return _say((w) => w.codeLabel);
    _try(() async {
      final person = await widget.help.enter(
        mobile: _number.text,
        code: _code.text,
      );
      if (!mounted || _ask != _Ask.code) return;
      unawaited(HapticFeedback.mediumImpact());
      widget.onDone(person);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = _w;
    final (title, line, action, go) = switch (_ask) {
      _Ask.number => (w.number, w.numberWhy, w.sendCode, _sendCode),
      _Ask.name => (w.yourName, w.nameWhy, w.sendCode, _join),
      _Ask.code => (w.enterCode, w.codeSentTo(_number.text), w.goOn, _enter),
    };
    return WaterSheet(
      controller: _scroll,
      waterHeight: widget.waterHeight,
      colour: Tones.surface,
      keepTopBar: true,
      topBar: Align(
        alignment: Alignment.centerLeft,
        child: WaterButton(
          label: _ask == _Ask.number ? w.back : w.changeNumber,
          icon: Icons.chevron_left_rounded,
          onPressed: () {
            if (!goBack()) widget.onBack();
          },
        ),
      ),
      titleBlock: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WaterTitle(title, announce: true),
          const SizedBox(height: 2),
          WaterLine(line),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
        child: AutofillGroup(
          child: switch (_ask) {
            _Ask.number => _numberBox(),
            _Ask.name => _nameBoxes(),
            _Ask.code => _codeBoxes(),
          },
        ),
      ),
      bottom: BottomAction(
        label: action,
        busy: _busy,
        onPressed: go,
        note: !widget.help.isSample(Part.signIn)
            ? null
            : _ask == _Ask.code
            ? w.anyCode
            : w.noSms,
      ),
    );
  }

  TextStyle get _big => Theme.of(
    context,
  ).textTheme.titleMedium!.copyWith(fontSize: 24, letterSpacing: 1.5);

  Widget _numberBox() => TextField(
    key: const ValueKey(_Ask.number),
    controller: _number,
    autofocus: true,
    keyboardType: TextInputType.phone,
    textInputAction: TextInputAction.done,
    autofillHints: const [AutofillHints.telephoneNumberNational],
    inputFormatters: [_TenDigits()],
    style: _big,
    decoration: fieldLook(
      context,
      hint: _w.numberHint,
      error: _wrong?.call(_w),
      before: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 10, 0),
        child: Text('+91', style: _big.copyWith(letterSpacing: 0)),
      ),
    ).copyWith(prefixIconConstraints: const BoxConstraints(minHeight: 0)),
    onChanged: (_) {
      if (_wrong != null) setState(() => _wrong = null);
    },
    onSubmitted: (_) => _sendCode(),
  );

  Widget _nameBoxes() => Column(
    key: const ValueKey(_Ask.name),
    children: [
      TextField(
        controller: _first,
        autofocus: true,
        textInputAction: TextInputAction.next,
        textCapitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.givenName],
        style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 20),
        decoration: fieldLook(context, label: _w.firstName),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _last,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.familyName],
        style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 20),
        decoration: fieldLook(
          context,
          label: _w.lastName,
          error: _wrong?.call(_w),
        ),
        onSubmitted: (_) => _join(),
      ),
    ],
  );

  Widget _codeBoxes() {
    final text = Theme.of(context).textTheme, wrong = _wrong;
    return Column(
      key: const ValueKey(_Ask.code),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CodeField(
          controller: _code,
          label: _w.codeLabel,
          wrong: wrong != null,
          onChanged: () => setState(() => _wrong = null),
          onFull: _enter,
        ),
        if (wrong != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Semantics(
              liveRegion: true,
              child: Text(
                wrong(_w),
                style: text.bodyMedium!.copyWith(color: Tones.care),
              ),
            ),
          ),
        const SizedBox(height: 14),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            if (_wait > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  _w.sendAgainIn(_wait),
                  style: text.bodyMedium!.copyWith(color: Tones.inkSoft),
                ),
              )
            else ...[
              Text(
                _w.noCode,
                style: text.bodyMedium!.copyWith(color: Tones.inkSoft),
              ),
              TextButton(onPressed: _again, child: Text(_w.sendAgain)),
            ],
          ],
        ),
      ],
    );
  }
}

/// Keeps ten digits, also when a number is pasted or filled in with +91 or 0
/// before it.
class _TenDigits extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue now,
  ) {
    var digits = now.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10) {
      digits = digits.replaceFirst(RegExp('^(?:0091|91|0)'), '');
    }
    if (digits.length > 10) digits = digits.substring(0, 10);
    if (digits == now.text) return now;
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}

/// Six boxes that are really one, so the phone can fill in the code from the
/// SMS and a screen reader meets a single box.
class _CodeField extends StatefulWidget {
  const _CodeField({
    required this.controller,
    required this.label,
    required this.wrong,
    required this.onChanged,
    required this.onFull,
  });

  final TextEditingController controller;
  final String label;
  final bool wrong;
  final VoidCallback onChanged, onFull;

  @override
  State<_CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<_CodeField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final typed = widget.controller.text;
    return Stack(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < 6; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Tones.ground,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        width: 2,
                        color: widget.wrong
                            ? Tones.care
                            : _focus.hasFocus && i == typed.length
                            ? Tones.you
                            : i < typed.length
                            ? Tones.shared
                            : const Color(0xFFC4D1CF),
                      ),
                    ),
                    child: Text(
                      i < typed.length ? typed[i] : '',
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(
                        fontFamily: 'Anek Latin',
                        fontSize: 28,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        color: Tones.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned.fill(
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            autofocus: true,
            showCursor: false,
            enableInteractiveSelection: false,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            style: const TextStyle(color: Colors.transparent, fontSize: 28),
            decoration: InputDecoration(
              border: InputBorder.none,
              semanticCounterText: '',
              label: Text(
                widget.label,
                style: const TextStyle(color: Colors.transparent),
              ),
              floatingLabelBehavior: FloatingLabelBehavior.never,
            ),
            onChanged: (code) {
              widget.onChanged();
              // Goes on by itself at the sixth digit.
              if (code.length == 6) widget.onFull();
            },
          ),
        ),
      ],
    );
  }
}

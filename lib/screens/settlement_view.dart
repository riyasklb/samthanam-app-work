import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/mediator.dart';
import '../data/word_file.dart';
import '../theme.dart';
import '../widgets/fold.dart';
import '../widgets/legal_aid.dart';
import '../widgets/send_bar.dart';
import '../widgets/sheet.dart';
import '../widgets/step_row.dart';
import '../widgets/stillness.dart';
import '../widgets/way_row.dart';
import '../words.dart';

/// Where to go when the other person says no.
enum Way { lawyer, notice, law, court }

/// 3. The settlement. The answer first, the reasons one tap away.
class SettlementView extends StatefulWidget {
  const SettlementView({
    super.key,
    required this.words,
    required this.suggestion,
    required this.waterHeight,
    required this.onBack,
    required this.onDelete,
    required this.ways,
    required this.onWay,
    this.startAt = 0,
    this.canChange = true,
  });

  final Words words;
  final Suggestion suggestion;
  final double waterHeight;
  final VoidCallback onBack, onDelete;

  /// Given how far the page was scrolled, to come back to the same spot.
  final void Function(Way way, double scrolled) onWay;
  final List<Way> ways;
  final double startAt;

  /// False when it was opened from "my things": then back leads there.
  final bool canChange;

  @override
  State<SettlementView> createState() => _SettlementViewState();
}

class _SettlementViewState extends State<SettlementView> {
  late final _scroll = ScrollController(initialScrollOffset: widget.startAt);

  Suggestion get _s => widget.suggestion;
  Words get _words => widget.words;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// What leaves the phone follows the language the suggestion is in.
  Words get _outgoing => Words(ml: _s.malayalam && !_s.inWrongLanguage);

  String _text() {
    final w = _outgoing;
    return [
      if (_s.isExample) w.exampleNote else w.sendIntro,
      '',
      for (final (i, step) in _s.steps.indexed) '${i + 1}. $step',
      '',
      w.byAi,
    ].join('\n');
  }

  ({String name, Uint8List bytes}) _file() {
    final w = _outgoing;
    List<String> lines(String text) =>
        text.isEmpty ? const [] : text.split('\n');
    return (
      name: '${w.fileName}.docx',
      bytes: wordFile(
        title: w.settle,
        note: _s.isExample ? '${w.exampleNote} ${w.byAi}' : w.byAi,
        sections: [
          (title: w.settle, lines: _s.steps, numbered: true),
          (title: w.understood, lines: lines(_s.summary), numbered: false),
          (
            title: w.why,
            lines: [
              ...lines(_s.needs),
              if (_s.cases.isNotEmpty) ...[w.cases, ..._s.cases],
            ],
            numbered: false,
          ),
          (
            title: w.care,
            lines: [...lines(_s.care), w.lawyer],
            numbered: false,
          ),
        ].where((s) => s.lines.isNotEmpty).toList(),
      ),
    );
  }

  Future<void> _delete() async {
    final w = _words;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Tones.surface,
        title: Text(
          w.deleteAsk,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(w.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Tones.care),
            onPressed: () => Navigator.pop(context, true),
            child: Text(w.deleteYes),
          ),
        ],
      ),
    );
    if (yes == true && mounted) widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final w = _words, s = _s, money = s.money;
    final text = Theme.of(context).textTheme;
    final note = s.isExample
        ? w.exampleNote
        : s.inWrongLanguage
        ? w.otherLanguage
        : null;
    return WaterSheet(
      controller: _scroll,
      waterHeight: widget.waterHeight,
      colour: Tones.surface,
      keepTopBar: true,
      topBar: Align(
        alignment: Alignment.centerLeft,
        child: WaterButton(
          label: widget.canChange ? w.change : w.back,
          icon: Icons.chevron_left_rounded,
          onPressed: widget.onBack,
        ),
      ),
      titleBlock: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WaterTitle(w.settle, announce: true),
          if (note != null)
            Text(
              note,
              style: text.bodyMedium!.copyWith(color: Tones.onWaterCare),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (money != null) ...[
              _MoneyPicture(words: w, money: money),
              const SizedBox(height: 26),
            ],
            for (final (i, step) in s.steps.indexed)
              StepRow(number: i + 1, step: step, last: i == s.steps.length - 1),
            const SizedBox(height: 10),
            _IfNot(
              words: w,
              ways: widget.ways,
              onWay: (way) => widget.onWay(way, _scroll.offset),
            ),
            const SizedBox(height: 22),
            if (s.summary.isNotEmpty)
              Fold(title: w.understood, body: s.summary),
            if (s.needs.isNotEmpty || s.cases.isNotEmpty)
              Fold(
                title: w.why,
                body: [
                  if (s.needs.isNotEmpty) s.needs,
                  if (s.cases.isNotEmpty) ...[w.cases, ...s.cases],
                ].join('\n'),
              ),
            Fold(
              title: w.care,
              body: [if (s.care.isNotEmpty) s.care, w.lawyer].join('\n'),
            ),
            if (!s.isExample) ...[
              const Divider(height: 1, color: Tones.line),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    foregroundColor: Tones.inkQuiet,
                  ),
                  onPressed: _delete,
                  child: Text(w.delete),
                ),
              ),
            ],
          ],
        ),
      ),
      bottom: SendBar(words: w, text: _text, file: _file, note: w.byAi),
    );
  }
}

/// What to do if the other person says no. Quiet, but easy to find: it comes
/// right after the steps.
class _IfNot extends StatelessWidget {
  const _IfNot({required this.words, required this.ways, required this.onWay});

  final Words words;
  final List<Way> ways;
  final ValueChanged<Way> onWay;

  @override
  Widget build(BuildContext context) {
    final w = words;
    WayRow row(Way way) {
      final (icon, title, more) = switch (way) {
        Way.lawyer => (
          Icons.person_search_rounded,
          w.seeLawyer,
          w.seeLawyerMore,
        ),
        Way.notice => (Icons.edit_document, w.writeNotice, w.writeNoticeMore),
        Way.law => (Icons.menu_book_rounded, w.whatLaw, w.whatLawMore),
        Way.court => (Icons.event_available_rounded, w.myCase, w.myCaseMore),
      };
      return WayRow(
        icon: icon,
        title: title,
        more: more,
        onTap: () => onWay(way),
      );
    }

    const line = Divider(height: 1, indent: 78, color: Color(0xFFCBE3D8));
    return Material(
      color: const Color(0xFFEBF6F1),
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Semantics(
              header: true,
              child: Text(
                w.ifNot,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium!.copyWith(fontSize: 21),
              ),
            ),
          ),
          for (final way in ways) ...[row(way), line],
          WayRow(
            icon: Icons.call_rounded,
            title: w.freeAid,
            more: w.freeAidMore,
            onTap: () => ringLegalAid(context, w),
          ),
        ],
      ),
    );
  }
}

/// What could come back: the sure part, and the part still open.
class _MoneyPicture extends StatelessWidget {
  const _MoneyPicture({required this.words, required this.money});

  final Words words;
  final Money money;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final still = prefersStillness(context);
    final whole = money.sure + money.open;
    Widget part(
      int amount,
      String label,
      Color colour,
      CrossAxisAlignment to,
    ) => Flexible(
      child: Column(
        crossAxisAlignment: to,
        children: [
          Text(
            rupees(amount),
            style: text.titleMedium!.copyWith(color: colour),
          ),
          Text(
            label,
            textAlign: to == CrossAxisAlignment.end
                ? TextAlign.end
                : TextAlign.start,
            style: text.bodyMedium!.copyWith(fontSize: 16, color: colour),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          words.couldGet,
          style: text.bodyMedium!.copyWith(color: Tones.inkSoft),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${rupees(money.sure)} – ${rupees(whole)}',
              maxLines: 1,
              style: const TextStyle(
                fontFamily: 'Anek Latin',
                fontSize: 40,
                height: 1.25,
                letterSpacing: -0.9,
                fontWeight: FontWeight.w700,
                color: Tones.ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Fills once, as the sheet arrives: first what is sure, then the rest.
        ExcludeSemantics(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: still ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 1500),
            curve: const Interval(0.3, 1, curve: Curves.easeInOutCubic),
            builder: (context, t, _) => CustomPaint(
              size: const Size(double.infinity, 22),
              painter: _BarPainter(sure: money.sure / whole, filled: t),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            part(
              money.sure,
              words.notDisputed,
              Tones.sharedText,
              CrossAxisAlignment.start,
            ),
            const SizedBox(width: 12),
            part(
              money.open,
              words.dependsOnBill,
              Tones.themText,
              CrossAxisAlignment.end,
            ),
          ],
        ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({required this.sure, required this.filled});

  /// The share nobody disputes, and how much of the bar is drawn so far.
  final double sure, filled;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 4.0, tight = Radius.circular(3);
    final end = Radius.circular(size.height / 2);
    final split = (size.width - gap) * sure, reach = size.width * filled;
    final green = RRect.fromLTRBAndCorners(
      0,
      0,
      split,
      size.height,
      topLeft: end,
      bottomLeft: end,
      topRight: tight,
      bottomRight: tight,
    );
    final amber = RRect.fromLTRBAndCorners(
      split + gap,
      0,
      size.width,
      size.height,
      topLeft: tight,
      bottomLeft: tight,
      topRight: end,
      bottomRight: end,
    );
    final empty = Paint()..color = const Color(0xFFE8EFF0);
    canvas
      ..drawRRect(green, empty)
      ..drawRRect(amber, empty)
      ..clipRect(Rect.fromLTWH(0, 0, reach, size.height))
      ..drawRRect(green, Paint()..color = Tones.shared)
      ..drawRRect(amber, Paint()..color = Tones.them);
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.sure != sure || old.filled != filled;
}

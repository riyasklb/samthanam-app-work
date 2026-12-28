import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/mediator.dart';
import '../data/word_file.dart';
import '../theme.dart';
import '../widgets/sheet.dart';
import '../widgets/stillness.dart';
import '../words.dart';

/// 3. The settlement. The answer first, the reasons one tap away.
class SettlementView extends StatefulWidget {
  const SettlementView({
    super.key,
    required this.words,
    required this.suggestion,
    required this.waterHeight,
    required this.onBack,
    required this.onDelete,
  });

  final Words words;
  final Suggestion suggestion;
  final double waterHeight;
  final VoidCallback onBack, onDelete;

  @override
  State<SettlementView> createState() => _SettlementViewState();
}

class _SettlementViewState extends State<SettlementView> {
  final _scroll = ScrollController();
  final _sendKey = GlobalKey();
  String? _open;

  Suggestion get _s => widget.suggestion;
  Words get _words => widget.words;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// What leaves the phone follows the language the suggestion is in.
  Words get _outgoing => Words(ml: _s.malayalam && !_s.inWrongLanguage);

  Future<void> _share(ShareParams Function(Rect? from) params) async {
    final box = _sendKey.currentContext?.findRenderObject() as RenderBox?;
    // iPads need to know where the share sheet comes from.
    final from = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    try {
      await SharePlus.instance.share(params(from));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_words.couldNotShare)));
    }
  }

  void _send() {
    final w = _outgoing;
    _share(
      (from) => ShareParams(
        sharePositionOrigin: from,
        text: [
          if (_s.isExample) w.exampleNote else w.sendIntro,
          '',
          for (final (i, step) in _s.steps.indexed) '${i + 1}. $step',
          '',
          w.byAi,
        ].join('\n'),
      ),
    );
  }

  void _word() {
    final w = _outgoing;
    final name = '${w.fileName}.docx';
    List<String> lines(String text) =>
        text.isEmpty ? const [] : text.split('\n');
    final bytes = wordFile(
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
        (title: w.care, lines: [...lines(_s.care), w.lawyer], numbered: false),
      ].where((s) => s.lines.isNotEmpty).toList(),
    );
    _share(
      (from) => ShareParams(
        sharePositionOrigin: from,
        files: [
          XFile.fromData(
            bytes,
            name: name,
            mimeType:
                'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
          ),
        ],
        fileNameOverrides: [name],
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
      topBar: Align(
        alignment: Alignment.centerLeft,
        child: WaterButton(
          label: w.change,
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
              _Step(number: i + 1, step: step, last: i == s.steps.length - 1),
            const SizedBox(height: 10),
            if (s.summary.isNotEmpty)
              _fold('understood', w.understood, s.summary),
            if (s.needs.isNotEmpty || s.cases.isNotEmpty)
              _fold(
                'why',
                w.why,
                [
                  if (s.needs.isNotEmpty) s.needs,
                  if (s.cases.isNotEmpty) ...[w.cases, ...s.cases],
                ].join('\n'),
              ),
            _fold(
              'care',
              w.care,
              [if (s.care.isNotEmpty) s.care, w.lawyer].join('\n'),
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
      bottom: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Tones.line)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: FilledButton(
                        key: _sendKey,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          textStyle: text.titleMedium,
                        ),
                        onPressed: _send,
                        child: Text(w.send, textAlign: TextAlign.center),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Semantics(
                      button: true,
                      label: w.word,
                      excludeSemantics: true,
                      onTap: _word,
                      child: Material(
                        color: Tones.sharedTint,
                        borderRadius: BorderRadius.circular(22),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _word,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 78),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.file_download_outlined,
                                  color: Tones.deep,
                                ),
                                Text(
                                  'Word',
                                  style: text.titleMedium!.copyWith(
                                    fontSize: 16,
                                    height: 1.2,
                                    color: Tones.deep,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                w.byAi,
                textAlign: TextAlign.center,
                style: text.bodySmall!.copyWith(color: Tones.inkQuiet),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fold(String id, String title, String body) {
    final open = _open == id;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: Tones.line),
        Semantics(
          button: true,
          expanded: open,
          child: InkWell(
            onTap: () => setState(() => _open = open ? null : id),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 54),
              child: Row(
                children: [
                  Expanded(child: Text(title, style: text.titleMedium)),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(
                      Icons.expand_more_rounded,
                      color: Tones.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in body.split('\n'))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      line,
                      style: text.bodyMedium!.copyWith(
                        height: 1.5,
                        color: Tones.inkSoft,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A numbered step, joined to the next one: this is a path to follow.
class _Step extends StatelessWidget {
  const _Step({required this.number, required this.step, required this.last});

  final int number;
  final String step;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            Container(
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Tones.deep,
                shape: BoxShape.circle,
              ),
              width: 34,
              height: 34,
              child: Text(
                '$number',
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  fontFamily: 'Anek Latin',
                  fontSize: 18,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: Tones.surface,
                ),
              ),
            ),
            if (!last)
              Expanded(
                child: Container(
                  width: 3,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBFE3D3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 4, bottom: last ? 8 : 20),
            child: Text(
              step,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge!.copyWith(fontSize: 19, height: 1.45),
            ),
          ),
        ),
      ],
    ),
  );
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

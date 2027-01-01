import 'package:flutter/material.dart';

import '../data/help.dart';
import '../theme.dart';
import '../widgets/fold.dart';
import '../widgets/look.dart';
import '../widgets/sheet.dart';
import '../widgets/step_row.dart';
import '../words.dart';

/// What the law says: the answer in a sentence or two, then what to do. The
/// laws themselves are one tap away.
class OpinionView extends StatefulWidget {
  const OpinionView({
    super.key,
    required this.words,
    required this.opinion,
    required this.sample,
    required this.waterHeight,
    required this.onNotice,
    required this.onBack,
  });

  final Words words;
  final Opinion opinion;
  final bool sample;
  final double waterHeight;
  final VoidCallback onNotice, onBack;

  @override
  State<OpinionView> createState() => _OpinionViewState();
}

class _OpinionViewState extends State<OpinionView> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.words, o = widget.opinion;
    final text = Theme.of(context).textTheme;
    return WaterSheet(
      controller: _scroll,
      waterHeight: widget.waterHeight,
      colour: Tones.surface,
      keepTopBar: true,
      topBar: Align(
        alignment: Alignment.centerLeft,
        child: WaterButton(
          label: w.back,
          icon: Icons.chevron_left_rounded,
          onPressed: widget.onBack,
        ),
      ),
      titleBlock: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WaterTitle(w.whatLaw, announce: true),
          if (widget.sample) WaterLine(w.sample, care: true),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              o.answer,
              style: text.titleMedium!.copyWith(fontSize: 23, height: 1.45),
            ),
            const SizedBox(height: 24),
            SheetHeading(w.canDo),
            const SizedBox(height: 4),
            for (final (i, step) in o.steps.indexed)
              StepRow(number: i + 1, step: step, last: i == o.steps.length - 1),
            const SizedBox(height: 14),
            if (o.laws.isNotEmpty) Fold(title: w.laws, body: o.laws.join('\n')),
            if (o.judgments.isNotEmpty)
              Fold(title: w.judgments, body: o.judgments.join('\n')),
            Fold(title: w.care, body: w.lawyer),
          ],
        ),
      ),
      bottom: BottomAction(
        label: w.writeNotice,
        onPressed: widget.onNotice,
        note: w.byAi,
      ),
    );
  }
}

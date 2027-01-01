import 'package:flutter/material.dart';

import '../data/help.dart';
import '../theme.dart';
import '../widgets/look.dart';
import '../widgets/sheet.dart';
import '../words.dart';

/// The lawyer has been asked. Said on the water, like the good news it is, and
/// honest that nothing is confirmed yet.
class DoneView extends StatelessWidget {
  const DoneView({
    super.key,
    required this.words,
    required this.visit,
    required this.sample,
    required this.onDone,
  });

  final Words words;
  final Visit visit;
  final bool sample;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final w = words, text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: WaterSheet.maxWidth),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, space) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: space.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: space.maxHeight * 0.4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            WaterTitle(w.asked, announce: true),
                            const SizedBox(height: 12),
                            Text(
                              '${w.weekday(visit.when)}, ${w.day(visit.when)}\n${w.time(visit.when)}',
                              style: text.headlineMedium!.copyWith(
                                fontSize: 27,
                                height: 1.4,
                                color: Tones.sharedGlow,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              visit.lawyer,
                              style: text.titleMedium!.copyWith(
                                fontSize: 20,
                                color: Tones.onWater,
                              ),
                            ),
                            const SizedBox(height: 16),
                            WaterLine(
                              sample ? w.sample : w.askedMore,
                              care: sample,
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Tones.onWater,
                            foregroundColor: Tones.deep,
                          ),
                          onPressed: onDone,
                          child: Text(w.fine),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

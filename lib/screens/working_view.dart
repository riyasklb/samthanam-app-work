import 'package:flutter/material.dart';

import '../data/mediator.dart';
import '../theme.dart';
import '../widgets/sheet.dart';
import '../words.dart';

/// 2. The AI works on it, or on a notice, or on what the law says. The two sides move closer at each stage, and it
/// moves on by itself.
class WorkingView extends StatelessWidget {
  const WorkingView({
    super.key,
    required this.words,
    required this.title,
    required this.foundTitle,
    required this.lines,
    required this.step,
    required this.found,
    required this.trouble,
    required this.onRetry,
    required this.onBack,
  });

  /// Room for the words on a short phone.
  static const wordsHeight = 372.0;

  final Words words;
  final String title, foundTitle;
  final List<String> lines;

  /// The stage under way: 0, 1 or 2. Past 2, all are done.
  final int step;
  final bool found;
  final Trouble? trouble;
  final VoidCallback onRetry, onBack;

  @override
  Widget build(BuildContext context) {
    final w = words, trouble = this.trouble;
    final text = Theme.of(context).textTheme;
    final quiet = TextButton.styleFrom(foregroundColor: Tones.onWater);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: WaterSheet.maxWidth),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, space) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: space.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: (space.maxHeight - wordsHeight).clamp(
                            space.maxHeight * 0.3,
                            space.maxHeight * 0.54,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              liveRegion: true,
                              child: Text(
                                trouble != null
                                    ? w.troubleTitle
                                    : found
                                    ? foundTitle
                                    : title,
                                style: text.headlineMedium!.copyWith(
                                  color: Tones.onWater,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            if (trouble != null)
                              Text(
                                w.trouble(trouble),
                                style: text.bodyLarge!.copyWith(
                                  color: Tones.onWaterSoft,
                                ),
                              )
                            else
                              for (final (i, line) in lines.indexed)
                                _StageLine(
                                  line,
                                  done: i < step,
                                  now: i == step,
                                ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: trouble != null
                            ? Column(
                                children: [
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Tones.onWater,
                                      foregroundColor: Tones.deep,
                                    ),
                                    onPressed: onRetry,
                                    child: Text(w.tryAgain),
                                  ),
                                  const SizedBox(height: 4),
                                  TextButton(
                                    style: quiet,
                                    onPressed: onBack,
                                    child: Text(w.goBack),
                                  ),
                                ],
                              )
                            : found
                            ? const SizedBox(height: 48)
                            : Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      w.mayTake,
                                      style: text.bodyMedium!.copyWith(
                                        color: Tones.onWaterSoft,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  TextButton(
                                    style: quiet,
                                    onPressed: onBack,
                                    child: Text(w.cancel),
                                  ),
                                ],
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

class _StageLine extends StatelessWidget {
  const _StageLine(this.line, {required this.done, required this.now});

  final String line;
  final bool done, now;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        SizedBox.square(
          dimension: 26,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, a) =>
                ScaleTransition(scale: a, child: child),
            child: done
                ? const Icon(
                    Icons.check_circle_rounded,
                    key: ValueKey(true),
                    size: 26,
                    color: Tones.sharedGlow,
                  )
                : Container(
                    key: const ValueKey(false),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 3,
                        color: now ? Tones.sharedGlow : const Color(0x66D5EBE3),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            line,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontSize: 19,
              height: 1.4,
              fontWeight: now ? FontWeight.w600 : FontWeight.w400,
              color: now ? Tones.onWater : Tones.onWaterSoft,
            ),
          ),
        ),
      ],
    ),
  );
}

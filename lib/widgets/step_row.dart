import 'package:flutter/material.dart';

import '../theme.dart';

/// A numbered step, joined to the next one: this is a path to follow.
class StepRow extends StatelessWidget {
  const StepRow({
    super.key,
    required this.number,
    required this.step,
    required this.last,
  });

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

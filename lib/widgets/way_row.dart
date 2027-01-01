import 'package:flutter/material.dart';

import '../theme.dart';

/// One way on: an icon, what it does, and a tap.
class WayRow extends StatelessWidget {
  const WayRow({
    super.key,
    required this.icon,
    required this.title,
    this.more,
    required this.onTap,
    this.plain = false,
  });

  final IconData icon;
  final String title;
  final String? more;

  /// Null for a row that only tells something.
  final VoidCallback? onTap;

  /// On a white sheet the icon needs a tint of its own.
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme, more = this.more;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 11, 12, 11),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: plain ? Tones.sharedTint : Tones.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: Tones.deep, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      if (more != null)
                        Text(
                          more,
                          style: text.bodyMedium!.copyWith(
                            fontSize: 16,
                            height: 1.35,
                            color: Tones.inkSoft,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onTap != null)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Tones.inkQuiet,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

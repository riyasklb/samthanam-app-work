import 'package:flutter/material.dart';

import '../data/caller.dart';
import '../theme.dart';
import '../words.dart';

/// Rings the free legal aid line. If the phone can't, says which number to dial.
Future<void> ringLegalAid(BuildContext context, Words words) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await callLegalAid()) return;
  messenger.showSnackBar(SnackBar(content: Text(words.couldNotCall)));
}

/// Always at the bottom of the lawyers page: a person to talk to, for free.
class LegalAidBar extends StatelessWidget {
  const LegalAidBar({super.key, required this.words});

  final Words words;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Tones.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: () => ringLegalAid(context, words),
              icon: const Icon(Icons.call_rounded, size: 24),
              label: Text(words.callAid),
            ),
            const SizedBox(height: 8),
            Text(
              words.aidNote,
              textAlign: TextAlign.center,
              style: text.bodySmall!.copyWith(color: Tones.inkQuiet),
            ),
          ],
        ),
      ),
    );
  }
}

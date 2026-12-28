import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/sheet.dart';
import '../words.dart';

/// While the person speaks. The water moves with their voice, and their words
/// appear on it.
class ListeningView extends StatefulWidget {
  const ListeningView({
    super.key,
    required this.words,
    required this.story,
    required this.onDone,
  });

  final Words words;
  final TextEditingController story;
  final VoidCallback onDone;

  @override
  State<ListeningView> createState() => _ListeningViewState();
}

class _ListeningViewState extends State<ListeningView> {
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: WaterSheet.maxWidth),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 5),
                Expanded(
                  flex: 5,
                  child: ListenableBuilder(
                    listenable: widget.story,
                    builder: (context, _) {
                      final said = widget.story.text;
                      // Newest words stay in view.
                      return ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (r) => const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0xFF000000)],
                          stops: [0, 0.16],
                        ).createShader(r),
                        child: SingleChildScrollView(
                          reverse: true,
                          padding: const EdgeInsets.only(top: 28),
                          child: Semantics(
                            liveRegion: said.isEmpty,
                            child: Text(
                              said.isEmpty ? widget.words.listening : said,
                              style: text.headlineMedium!.copyWith(
                                fontSize: said.isEmpty ? 32 : 27,
                                height: 1.4,
                                fontWeight: said.isEmpty
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: Tones.onWater,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Tones.onWater,
                    foregroundColor: Tones.deep,
                  ),
                  onPressed: widget.onDone,
                  icon: const Icon(Icons.check_rounded, size: 26),
                  label: Text(widget.words.done),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

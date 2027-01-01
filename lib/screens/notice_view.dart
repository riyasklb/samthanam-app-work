import 'package:flutter/material.dart';

import '../data/word_file.dart';
import '../theme.dart';
import '../widgets/look.dart';
import '../widgets/send_bar.dart';
import '../widgets/sheet.dart';
import '../widgets/way_row.dart';
import '../words.dart';

/// The notice, on paper. A tap anywhere on it changes it.
class NoticeView extends StatefulWidget {
  const NoticeView({
    super.key,
    required this.words,
    required this.notice,
    required this.sample,
    required this.waterHeight,
    required this.onChanged,
    required this.onLawyer,
    required this.onBack,
  });

  final Words words;
  final String notice;
  final bool sample;
  final double waterHeight;
  final ValueChanged<String> onChanged;
  final VoidCallback onLawyer, onBack;

  @override
  State<NoticeView> createState() => _NoticeViewState();
}

class _NoticeViewState extends State<NoticeView> {
  final _scroll = ScrollController();
  late final _text = TextEditingController(text: widget.notice);

  @override
  void dispose() {
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.words, text = Theme.of(context).textTheme;
    return WaterSheet(
      controller: _scroll,
      waterHeight: widget.waterHeight,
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
          WaterTitle(w.noticeReady, announce: true),
          WaterLine(
            widget.sample ? w.sample : w.noticeEdit,
            care: widget.sample,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: Tones.surface,
                // Paper, so its corners are nearly square.
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F164F40),
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      w.noticeTitle,
                      textAlign: TextAlign.center,
                      style: text.titleMedium!.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _text,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      style: text.bodyLarge!.copyWith(height: 1.55),
                      decoration: InputDecoration.collapsed(
                        hintText: w.noticeTitle,
                      ),
                      onChanged: widget.onChanged,
                    ),
                  ],
                ),
              ),
            ),
            if (widget.sample)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  w.noticeEdit,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium!.copyWith(color: Tones.inkSoft),
                ),
              ),
            const SizedBox(height: 18),
            Material(
              color: const Color(0xFFE4F2EB),
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: WayRow(
                icon: Icons.person_search_rounded,
                title: w.showLawyer,
                more: w.noticeCare,
                onTap: widget.onLawyer,
              ),
            ),
          ],
        ),
      ),
      bottom: ColoredBox(
        color: Tones.surface,
        child: SendBar(
          words: w,
          note: w.byAi,
          text: () => '${w.noticeTitle}\n\n${_text.text}',
          file: () => (
            name: '${w.noticeFile}.docx',
            bytes: wordFile(
              title: w.noticeTitle,
              note: '',
              sections: [
                (title: '', lines: _text.text.split('\n'), numbered: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

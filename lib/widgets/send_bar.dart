import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../theme.dart';
import '../words.dart';

/// Send it, or take it as a Word file.
class SendBar extends StatefulWidget {
  const SendBar({
    super.key,
    required this.words,
    required this.text,
    required this.file,
    required this.note,
  });

  final Words words;

  /// Made only when they are needed, from what is on the page at that moment.
  final String Function() text;
  final ({String name, Uint8List bytes}) Function() file;
  final String note;

  @override
  State<SendBar> createState() => _SendBarState();
}

class _SendBarState extends State<SendBar> {
  final _sendKey = GlobalKey();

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
      ).showSnackBar(SnackBar(content: Text(widget.words.couldNotShare)));
    }
  }

  void _send() => _share(
    (from) => ShareParams(sharePositionOrigin: from, text: widget.text()),
  );

  void _word() {
    final file = widget.file();
    _share(
      (from) => ShareParams(
        sharePositionOrigin: from,
        files: [
          XFile.fromData(
            file.bytes,
            name: file.name,
            mimeType:
                'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
          ),
        ],
        fileNameOverrides: [file.name],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.words;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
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
              widget.note,
              textAlign: TextAlign.center,
              style: text.bodySmall!.copyWith(color: Tones.inkQuiet),
            ),
          ],
        ),
      ),
    );
  }
}

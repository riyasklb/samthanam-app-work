import 'package:flutter/material.dart';

import '../data/clarity.dart';
import '../data/lejit_mediator.dart';
import '../data/mediator.dart';
import '../theme.dart';
import '../widgets/sheet.dart';
import '../words.dart';

/// 1. Tell it. Everything the AI needs, in one place.
class TellView extends StatefulWidget {
  const TellView({
    super.key,
    required this.words,
    required this.story,
    required this.kind,
    required this.place,
    required this.notice,
    required this.waterHeight,
    required this.onLanguage,
    required this.onLast,
    required this.onSpeak,
    required this.onExample,
    required this.onKind,
    required this.onPlace,
    required this.onSuggest,
  });

  final Words words;
  final TextEditingController story;
  final Kind kind;
  final String place;
  final String? notice;
  final double waterHeight;
  final ValueChanged<bool> onLanguage;
  final VoidCallback? onLast;
  final VoidCallback onSpeak, onExample, onSuggest;
  final ValueChanged<Kind> onKind;
  final ValueChanged<String> onPlace;

  @override
  State<TellView> createState() => _TellViewState();
}

class _TellViewState extends State<TellView> {
  final _scroll = ScrollController();
  final _box = FocusNode();

  @override
  void didUpdateWidget(TellView old) {
    super.didUpdateWidget(old);
    // The message is at the top, which the keyboard may have pushed away.
    if (widget.notice != null &&
        widget.notice != old.notice &&
        _scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _box.dispose();
    super.dispose();
  }

  Future<void> _pickPlace() async {
    _box.unfocus();
    final w = widget.words;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Tones.surface,
      constraints: BoxConstraints(
        maxWidth: WaterSheet.maxWidth,
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          for (final place in Words.states.keys)
            ListTile(
              title: Text(
                w.place(place),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              trailing: place == widget.place
                  ? const Icon(Icons.check_rounded, color: Tones.sharedText)
                  : null,
              selected: place == widget.place,
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              onTap: () => Navigator.pop(context, place),
            ),
        ],
      ),
    );
    if (picked != null) widget.onPlace(picked);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.words, notice = widget.notice, onLast = widget.onLast;
    final text = Theme.of(context).textTheme;
    final careful = notice != null || widget.kind == Kind.police;
    return WaterSheet(
      controller: _scroll,
      waterHeight: widget.waterHeight,
      topBar: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              // Shrinks rather than cut the name on a small phone.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  w.appName,
                  style: text.titleMedium!.copyWith(
                    fontSize: 24,
                    color: Tones.onWater,
                  ),
                ),
              ),
            ),
          ),
          if (onLast != null)
            IconButton(
              tooltip: w.last,
              onPressed: onLast,
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: Tones.onWater,
                backgroundColor: const Color(0x99103F32),
              ),
              icon: const Icon(Icons.history_rounded),
            ),
          const SizedBox(width: 8),
          _Language(malayalam: w.ml, onChanged: widget.onLanguage),
        ],
      ),
      titleBlock: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WaterTitle(w.ask),
          const SizedBox(height: 4),
          Semantics(
            liveRegion: notice != null,
            child: Text(
              notice ?? (widget.kind == Kind.police ? w.danger : w.askMore),
              style: text.bodyMedium!.copyWith(
                color: careful ? Tones.onWaterCare : Tones.onWaterSoft,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        child: Transform.translate(
          offset: const Offset(0, -12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StoryBox(
                words: w,
                controller: widget.story,
                focus: _box,
                onSpeak: widget.onSpeak,
                onExample: widget.onExample,
              ),
              const SizedBox(height: 14),
              _Kinds(words: w, chosen: widget.kind, onChosen: widget.onKind),
              const SizedBox(height: 4),
              _PlaceRow(
                label: w.state,
                value: w.place(widget.place),
                onTap: _pickPlace,
              ),
            ],
          ),
        ),
      ),
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: FilledButton(
          onPressed: widget.onSuggest,
          child: Text(w.suggest, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

class _Language extends StatelessWidget {
  const _Language({required this.malayalam, required this.onChanged});

  final bool malayalam;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget side(String label, bool ml) {
      final chosen = ml == malayalam;
      return Semantics(
        button: true,
        selected: chosen,
        child: Material(
          color: chosen ? Tones.onWater : Colors.transparent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChanged(ml),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                label,
                locale: Locale(ml ? 'ml' : 'en'),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontSize: 16,
                  fontFamily: ml ? 'Anek Malayalam' : 'Anek Latin',
                  color: chosen ? Tones.deep : Tones.onWater,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: Color(0x99103F32),
        shape: StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [side('മലയാളം', true), side('English', false)],
          ),
        ),
      ),
    );
  }
}

class _StoryBox extends StatelessWidget {
  const _StoryBox({
    required this.words,
    required this.controller,
    required this.focus,
    required this.onSpeak,
    required this.onExample,
  });

  final Words words;
  final TextEditingController controller;
  final FocusNode focus;
  final VoidCallback onSpeak, onExample;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: Listenable.merge([focus, controller]),
      builder: (context, _) {
        final said = controller.text;
        final Widget? left;
        if (said.trim().isEmpty) {
          left = TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.only(right: 4),
              alignment: Alignment.centerLeft,
            ),
            onPressed: onExample,
            child: Text(words.example),
          );
        } else if (clarityOf(said) == Clarity.enough) {
          left = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, color: Tones.shared),
              const SizedBox(width: 6),
              Text(
                words.gotIt,
                style: text.bodyMedium!.copyWith(color: Tones.sharedText),
              ),
            ],
          );
        } else {
          left = null;
        }
        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.fromLTRB(18, 14, 12, 12),
          decoration: BoxDecoration(
            color: Tones.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: focus.hasFocus ? Tones.you : Tones.surface,
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F164F40),
                blurRadius: 28,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: controller,
                focusNode: focus,
                minLines: 4,
                maxLines: 7,
                maxLength: maxStory,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: text.bodyLarge,
                decoration:
                    InputDecoration.collapsed(
                      hintText: words.hint,
                      hintStyle: text.bodyLarge!.copyWith(
                        color: const Color(0xFF5A706A),
                      ),
                    ).copyWith(
                      counterText: '',
                      semanticCounterText: '',
                      hintMaxLines: 4,
                    ),
              ),
              const SizedBox(height: 8),
              // Wraps onto two lines when the text is large.
              Wrap(
                alignment: left == null
                    ? WrapAlignment.end
                    : WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ?left,
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(56, 56),
                      padding: const EdgeInsets.fromLTRB(14, 8, 18, 8),
                      shape: const StadiumBorder(),
                      backgroundColor: Tones.youText,
                      textStyle: text.titleMedium,
                    ),
                    onPressed: onSpeak,
                    icon: const Icon(Icons.mic_rounded, size: 26),
                    label: Text(words.speak),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Kinds extends StatelessWidget {
  const _Kinds({
    required this.words,
    required this.chosen,
    required this.onChosen,
  });

  final Words words;
  final Kind chosen;
  final ValueChanged<Kind> onChosen;

  static const _icons = {
    Kind.civil: Icons.home_rounded,
    Kind.family: Icons.diversity_1_rounded,
    Kind.business: Icons.storefront_rounded,
    Kind.police: Icons.shield_rounded,
  };

  @override
  Widget build(BuildContext context) {
    Widget tile(Kind kind) {
      final on = kind == chosen;
      return Expanded(
        child: Semantics(
          button: true,
          inMutuallyExclusiveGroup: true,
          selected: on,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: on ? Tones.sharedTint : const Color(0xFFE8EFF0),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                width: 2,
                color: on ? Tones.shared : const Color(0xFFE8EFF0),
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onChosen(kind),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(11, 6, 6, 6),
                    child: Row(
                      children: [
                        Icon(
                          _icons[kind],
                          size: 23,
                          color: on ? Tones.sharedText : Tones.inkQuiet,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            words.kind(kind),
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(fontSize: 16, height: 1.25),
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

    Widget row(Kind a, Kind b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [tile(a), const SizedBox(width: 10), tile(b)],
      ),
    );
    // Large text needs the whole width.
    if (MediaQuery.textScalerOf(context).scale(16) > 20) {
      return Column(
        children: [
          for (final (i, kind) in Kind.values.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(children: [tile(kind)]),
          ],
        ],
      );
    }
    return Column(
      children: [
        row(Kind.civil, Kind.family),
        const SizedBox(height: 10),
        row(Kind.business, Kind.police),
      ],
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label, value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Text(
                  label,
                  style: text.bodyMedium!.copyWith(color: Tones.inkSoft),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: text.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(Icons.expand_more_rounded, color: Tones.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

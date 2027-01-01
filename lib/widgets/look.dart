import 'package:flutter/material.dart';

import '../theme.dart';

/// The look of every box to type in.
InputDecoration fieldLook(
  BuildContext context, {
  String? label,
  String? hint,
  String? error,
  String? help,
  Widget? before,
}) {
  final text = Theme.of(context).textTheme;
  OutlineInputBorder border(Color colour, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: colour, width: width),
      );
  final quiet = text.bodyLarge!.copyWith(color: const Color(0xFF5A706A));
  return InputDecoration(
    labelText: label,
    labelStyle: quiet,
    floatingLabelStyle: text.bodyMedium!.copyWith(color: Tones.inkSoft),
    hintText: hint,
    hintStyle: quiet,
    errorText: error,
    errorMaxLines: 3,
    errorStyle: text.bodyMedium!.copyWith(color: Tones.care),
    helperText: help,
    helperMaxLines: 3,
    helperStyle: text.bodySmall!.copyWith(color: Tones.inkSoft),
    prefixIcon: before,
    filled: true,
    fillColor: Tones.ground,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    enabledBorder: border(const Color(0xFF8FA5A0)),
    focusedBorder: border(Tones.you, 2),
    errorBorder: border(Tones.care, 2),
    focusedErrorBorder: border(Tones.care, 2),
  );
}

/// Something to choose with one tap. Green when chosen.
class Choice extends StatelessWidget {
  const Choice({
    super.key,
    required this.chosen,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
  });

  final bool chosen;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: chosen,
    inMutuallyExclusiveGroup: true,
    child: Material(
      color: chosen ? Tones.sharedTint : const Color(0xFFE8EFF0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          width: 2,
          color: chosen ? Tones.shared : const Color(0xFFE8EFF0),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52, minWidth: 52),
          child: Padding(padding: padding, child: child),
        ),
      ),
    ),
  );
}

/// A heading inside a sheet.
class SheetHeading extends StatelessWidget {
  const SheetHeading(this.title, {super.key, this.more});

  final String title;
  final String? more;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme, more = this.more;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: text.titleMedium!.copyWith(fontSize: 20)),
          ),
          if (more != null)
            Text(
              more,
              style: text.bodyMedium!.copyWith(
                fontSize: 16,
                color: Tones.inkSoft,
              ),
            ),
        ],
      ),
    );
  }
}

/// The line under a title on the water. Warm when it needs care.
class WaterLine extends StatelessWidget {
  const WaterLine(this.line, {super.key, this.care = false});

  final String line;
  final bool care;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      line,
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: care ? Tones.onWaterCare : Tones.onWaterSoft,
      ),
    ),
  );
}

/// The one thing to do, at the bottom of a sheet.
class BottomAction extends StatelessWidget {
  const BottomAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.note,
  });

  final String label;
  final VoidCallback onPressed;
  final bool busy;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Tones.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: busy ? () {} : onPressed,
              child: busy
                  ? Semantics(
                      label: label,
                      child: const SizedBox.square(
                        dimension: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Tones.surface,
                        ),
                      ),
                    )
                  : Text(label, textAlign: TextAlign.center),
            ),
            if (note != null) ...[
              const SizedBox(height: 8),
              Text(
                note,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall!.copyWith(color: Tones.inkQuiet),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A page that has steps inside it. [goBack] is true when it took a step back
/// itself, and false when the page should close.
abstract interface class StepsBack {
  bool goBack();
}

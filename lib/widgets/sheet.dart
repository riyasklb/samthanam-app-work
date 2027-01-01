import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// A page that sits in the water: a title on the water itself, a sheet that
/// scrolls up over it, and one thing to do at the bottom.
class WaterSheet extends StatelessWidget {
  const WaterSheet({
    super.key,
    required this.controller,
    required this.topBar,
    required this.titleBlock,
    required this.body,
    required this.bottom,
    required this.waterHeight,
    this.colour = Tones.ground,
    this.keepTopBar = false,
  });

  static const maxWidth = 560.0;

  final ScrollController controller;
  final Widget topBar, titleBlock, body, bottom;

  /// How much water shows above the sheet.
  final double waterHeight;
  final Color colour;

  /// Keeps the way back in reach on a long page.
  final bool keepTopBar;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: Column(
        children: [
          // The page scrolls below the clock and the camera, never behind them.
          if (keepTopBar)
            // Clear water at rest. Once the page moves under it, it turns as
            // dark as the water behind the title, so no edge shows.
            ListenableBuilder(
              listenable: controller,
              builder: (context, bar) {
                // On a tablet its sides would show, as below.
                if (MediaQuery.sizeOf(context).width > maxWidth) return bar!;
                final moved = controller.hasClients
                    ? controller.offset
                    : controller.initialScrollOffset;
                return ColoredBox(
                  color: const Color(
                    0xFF124537,
                  ).withValues(alpha: (moved / 90).clamp(0, 0.92)),
                  child: bar,
                );
              },
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                  child: topBar,
                ),
              ),
            )
          else
            SizedBox(height: MediaQuery.paddingOf(context).top),
          Expanded(
            child: LayoutBuilder(
              builder: (context, space) => SingleChildScrollView(
                controller: controller,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(minHeight: _water(context)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                            child: keepTopBar ? null : topBar,
                          ),
                          // The ripples dim behind the words.
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient:
                                  MediaQuery.sizeOf(context).width > maxWidth
                                  ? null // On a tablet its edges would show, and there is room.
                                  : const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0x00124537),
                                        Color(0xC8124537),
                                        Color(0xF0103F32),
                                      ],
                                      stops: [0, 0.34, 1],
                                    ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                30,
                                24,
                                // The sheet's round corners overlap this.
                                18 + _corner,
                              ),
                              child: titleBlock,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ConstrainedBox(
                      // Reaches the bottom even when there is little in it.
                      constraints: BoxConstraints(
                        minHeight: math.max(
                          0,
                          space.maxHeight - _water(context),
                        ),
                      ),
                      child: _Lifted(colour: colour, child: body),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ColoredBox(
            color: colour,
            child: SafeArea(top: false, child: bottom),
          ),
        ],
      ),
    ),
  );

  /// The part of the water that is below the clock.
  double _water(BuildContext context) =>
      waterHeight - MediaQuery.paddingOf(context).top - (keepTopBar ? 66 : 0);

  static const _corner = 34.0;
}

/// Draws the sheet a little higher than it is laid out, so its round corners
/// sit on the water.
class _Lifted extends StatelessWidget {
  const _Lifted({required this.colour, required this.child});

  final Color colour;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned(
        top: -WaterSheet._corner,
        left: 0,
        right: 0,
        bottom: 0,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colour,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(WaterSheet._corner),
            ),
          ),
        ),
      ),
      child,
    ],
  );
}

/// A title on the water. Shrinks a little to stay on one line on a small phone,
/// but never when the person has asked for large text.
class WaterTitle extends StatelessWidget {
  const WaterTitle(this.title, {super.key, this.announce = false});

  final String title;
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(10) > 11.5;
    final text = Text(
      title,
      softWrap: large,
      style: Theme.of(
        context,
      ).textTheme.headlineLarge!.copyWith(color: Tones.onWater),
    );
    return Semantics(
      header: true,
      liveRegion: announce,
      child: large
          ? text
          : Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(fit: BoxFit.scaleDown, child: text),
            ),
    );
  }
}

/// A quiet button on the water.
class WaterButton extends StatelessWidget {
  const WaterButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.hint,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  /// Read aloud after the label, when the label alone doesn't say what it does.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final button = TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Tones.onWater,
        backgroundColor: const Color(0x99103F32),
        shape: const StadiumBorder(),
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.fromLTRB(
          icon == null ? 20 : 12,
          6,
          hint == null ? 20 : 10,
          6,
        ),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 24), const SizedBox(width: 4)],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          if (hint != null) const Icon(Icons.expand_more_rounded, size: 22),
        ],
      ),
    );
    return hint == null ? button : Semantics(hint: hint, child: button);
  }
}

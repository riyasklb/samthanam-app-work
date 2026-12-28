import 'package:flutter/widgets.dart';

/// Whether the person asked their phone for less movement. Android and iPhone
/// report it in different places.
bool prefersStillness(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

/// Covers the screen on an iPhone when the person leaves the app, so their
/// dispute can't be read in the list of recent apps. Android does the same in
/// MainActivity.kt.
class PrivacyCover extends StatefulWidget {
  const PrivacyCover({super.key, required this.name, required this.child});

  final String name;
  final Widget child;

  @override
  State<PrivacyCover> createState() => _PrivacyCoverState();
}

class _PrivacyCoverState extends State<PrivacyCover>
    with WidgetsBindingObserver {
  bool _away = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    setState(() => _away = state != AppLifecycleState.resumed);
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      if (_away)
        DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1C6654), Color(0xFF164F40), Color(0xFF0D362C)],
              stops: [0, 0.38, 1],
            ),
          ),
          child: Center(
            child: Text(
              widget.name,
              style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                color: Tones.onWater,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
    ],
  );
}

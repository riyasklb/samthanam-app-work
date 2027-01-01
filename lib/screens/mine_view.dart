import 'package:flutter/material.dart';

import '../app_model.dart';
import '../theme.dart';
import '../widgets/fold.dart';
import '../widgets/look.dart';
import '../widgets/sheet.dart';
import '../widgets/way_row.dart';

/// Everything the person has made or asked for, in one place. It only shows
/// what is there.
class MineView extends StatefulWidget {
  const MineView({
    super.key,
    required this.model,
    required this.waterHeight,
    required this.onSettlement,
    required this.onNotice,
    required this.onCourt,
    required this.onSignIn,
    required this.onSignOut,
    required this.onForget,
    required this.onBack,
    required this.onOpen,
  });

  final AppModel model;

  /// Asks what the lawyer has answered.
  final VoidCallback onOpen;
  final double waterHeight;
  final VoidCallback onSettlement, onNotice, onCourt;
  final VoidCallback onSignIn, onSignOut, onForget, onBack;

  @override
  State<MineView> createState() => _MineViewState();
}

class _MineViewState extends State<MineView> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.onOpen();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _forget() async {
    final w = widget.model.words;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Tones.surface,
        title: Text(
          w.forgetAllAsk,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(w.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Tones.care),
            onPressed: () => Navigator.pop(context, true),
            child: Text(w.deleteYes),
          ),
        ],
      ),
    );
    if (yes == true && mounted) widget.onForget();
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model, w = model.words, mine = model.mine;
    final last = model.last, visit = mine.visit, court = mine.court;
    final person = mine.person, next = court?.next;
    final things = [
      if (visit != null)
        WayRow(
          plain: true,
          icon: Icons.event_rounded,
          title: '${w.day(visit.when)}, ${w.time(visit.when)}',
          more: '${visit.lawyer}. ${w.visitState(visit.state)}',
          onTap: null,
        ),
      if (court != null)
        WayRow(
          plain: true,
          icon: Icons.event_available_rounded,
          title: w.myCaseTitle,
          more: next == null ? w.noHearing : '${w.nextHearing}: ${w.day(next)}',
          onTap: widget.onCourt,
        ),
      if (last != null)
        WayRow(
          plain: true,
          icon: Icons.handshake_outlined,
          title: w.lastSettlement,
          more: last.steps.first,
          onTap: widget.onSettlement,
        ),
      if (mine.notice != null)
        WayRow(
          plain: true,
          icon: Icons.edit_document,
          title: w.myNotice,
          onTap: widget.onNotice,
        ),
    ];
    final quiet = TextButton.styleFrom(
      padding: EdgeInsets.zero,
      foregroundColor: Tones.inkQuiet,
    );
    return WaterSheet(
      controller: _scroll,
      waterHeight: widget.waterHeight,
      colour: Tones.surface,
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
        children: [WaterTitle(w.mine, announce: true), WaterLine(w.mineWhy)],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, thing) in things.indexed) ...[
              if (i > 0)
                const Divider(height: 1, indent: 78, color: Tones.line),
              thing,
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [if (model.help != null) SheetHeading(w.account)],
              ),
            ),
            if (model.help != null)
              person == null
                  ? WayRow(
                      plain: true,
                      icon: Icons.smartphone_rounded,
                      title: w.signIn,
                      more: w.signInWhy,
                      onTap: widget.onSignIn,
                    )
                  : WayRow(
                      plain: true,
                      icon: Icons.person_rounded,
                      title: person.name,
                      more: '+91 ${person.mobile}',
                      onTap: null,
                    ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Fold(title: w.privacy, body: w.privacyMore),
                  const Divider(height: 1, color: Tones.line),
                  const SizedBox(height: 6),
                  if (person != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        style: quiet,
                        onPressed: widget.onSignOut,
                        child: Text(w.signOut),
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      style: quiet,
                      onPressed: _forget,
                      child: Text(w.forgetAll),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottom: const SizedBox.shrink(),
    );
  }
}

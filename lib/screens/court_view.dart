import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/help.dart';
import '../theme.dart';
import '../widgets/fold.dart';
import '../widgets/legal_aid.dart';
import '../widgets/look.dart';
import '../widgets/sheet.dart';
import '../words.dart';

/// A case that is already in court. The number is typed once; after that the
/// page opens on the date that matters.
class CourtView extends StatefulWidget {
  const CourtView({
    super.key,
    required this.words,
    required this.help,
    required this.saved,
    required this.remind,
    required this.waterHeight,
    required this.onFound,
    required this.onRemind,
    required this.onLooking,
    required this.onBack,
  });

  final Words words;
  final LegalHelp help;
  final CourtCase? saved;
  final bool remind;
  final double waterHeight;
  final ValueChanged<CourtCase> onFound;
  final ValueChanged<bool> onRemind, onLooking;
  final VoidCallback onBack;

  @override
  State<CourtView> createState() => _CourtViewState();
}

class _CourtViewState extends State<CourtView> implements StepsBack {
  final _scroll = ScrollController();
  final _cnr = TextEditingController();
  late bool _asking = widget.saved == null;
  bool _busy = false;
  HelpTrouble? _trouble;

  @override
  void dispose() {
    _scroll.dispose();
    _cnr.dispose();
    super.dispose();
  }

  @override
  bool goBack() {
    if (!_asking || widget.saved == null) return false;
    setState(() {
      _asking = false;
      _trouble = null;
    });
    return true;
  }

  Future<void> _find() async {
    final cnr = cleanCnr(_cnr.text);
    if (_busy) return;
    if (cnr.length != 16) {
      unawaited(HapticFeedback.lightImpact());
      return setState(() => _trouble = HelpTrouble.noSuchCase);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _busy = true;
      _trouble = null;
    });
    widget.onLooking(true);
    try {
      final found = await widget.help.findCase(cnr, malayalam: widget.words.ml);
      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      widget.onFound(found);
      setState(() => _asking = false);
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } on HelpException catch (e) {
      if (!mounted) return;
      setState(() => _trouble = e.trouble);
    }
    widget.onLooking(false);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.words, court = widget.saved;
    final asking = _asking || court == null;
    return WaterSheet(
      controller: _scroll,
      waterHeight: widget.waterHeight,
      colour: Tones.surface,
      keepTopBar: true,
      topBar: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          WaterButton(
            label: w.back,
            icon: Icons.chevron_left_rounded,
            onPressed: () {
              if (!goBack()) widget.onBack();
            },
          ),
          if (!asking) ...[
            const SizedBox(width: 10),
            Flexible(
              child: WaterButton(
                label: w.otherCase,
                onPressed: () => setState(() {
                  _asking = true;
                  _cnr.clear();
                }),
              ),
            ),
          ],
        ],
      ),
      titleBlock: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WaterTitle(w.myCaseTitle, announce: true),
          if (_busy)
            WaterLine(w.findingCase)
          else if (widget.help.isSample(Part.court))
            WaterLine(w.sample, care: true)
          else
            WaterLine(asking ? w.cnrAsk : court.court),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: asking ? _ask() : _found(court),
      ),
      bottom: asking
          ? BottomAction(label: w.myCase, busy: _busy, onPressed: _find)
          : LegalAidBar(words: w),
    );
  }

  Widget _ask() {
    final w = widget.words, trouble = _trouble;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.help.isSample(Part.court)) ...[
          Text(w.cnrAsk, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 14),
        ],
        TextField(
          controller: _cnr,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          inputFormatters: [_Cnr()],
          style: Theme.of(
            context,
          ).textTheme.titleMedium!.copyWith(fontSize: 21, letterSpacing: 1),
          decoration: fieldLook(
            context,
            label: w.cnrLabel,
            help: w.cnrHelp,
            error: trouble == null ? null : w.helpTrouble(trouble),
          ),
          onChanged: (typed) {
            if (_trouble != null) setState(() => _trouble = null);
            // Looks by itself once the whole number is there.
            if (cleanCnr(typed).length == 16) _find();
          },
          onSubmitted: (_) => _find(),
        ),
      ],
    );
  }

  Widget _found(CourtCase court) {
    final w = widget.words, next = court.next;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final left = next == null
        ? null
        : DateTime(
            next.year,
            next.month,
            next.day,
          ).difference(DateTime(now.year, now.month, now.day)).inHours;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
            decoration: BoxDecoration(
              color: Tones.deep,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  w.nextHearing,
                  style: text.bodyMedium!.copyWith(color: Tones.onWaterSoft),
                ),
                Text(
                  next == null ? w.noHearing : w.day(next),
                  style: text.headlineLarge!.copyWith(
                    fontSize: 36,
                    color: Tones.onWater,
                  ),
                ),
                if (next != null)
                  Text(
                    '${w.weekday(next)}, ${next.year}. ${w.inDays((left! / 24).round())}',
                    style: text.bodyMedium!.copyWith(color: Tones.sharedGlow),
                  ),
              ],
            ),
          ),
        ),
        if (next != null)
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 6,
            ),
            value: widget.remind,
            onChanged: widget.onRemind,
            activeTrackColor: Tones.shared,
            secondary: const Icon(
              Icons.notifications_active_outlined,
              color: Tones.sharedText,
            ),
            title: Text(w.remindMe, style: text.titleMedium),
          ),
        const SizedBox(height: 10),
        SheetHeading(w.caseFar, more: court.court),
        const SizedBox(height: 6),
        for (final stage in CourtStage.values)
          _StageRow(
            title: w.stage(stage),
            more: stage == court.stage ? w.now : null,
            done:
                stage.index < court.stage.index ||
                court.stage == CourtStage.decided,
            now: stage == court.stage,
            last: stage == CourtStage.values.last,
          ),
        const SizedBox(height: 10),
        if (court.orders.isNotEmpty)
          Fold(
            title: w.orders,
            body: [
              for (final day in court.orders) '${w.day(day)} ${day.year}',
            ].join('\n'),
          ),
        const Divider(height: 1, color: Tones.line),
        const SizedBox(height: 12),
        Text(
          '${w.cnrLabel}: ${court.cnr}',
          style: text.bodySmall!.copyWith(color: Tones.inkQuiet),
        ),
      ],
    );
  }
}

/// Capitals and digits only, sixteen at most. People often copy it with
/// hyphens.
class _Cnr extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue now,
  ) {
    var clean = cleanCnr(now.text);
    if (clean.length > 16) clean = clean.substring(0, 16);
    if (clean == now.text) return now;
    final at = clean.length == now.text.length
        ? now.selection
        : TextSelection.collapsed(offset: clean.length);
    return TextEditingValue(text: clean, selection: at);
  }
}

/// One stage of the case, joined to the next.
class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.title,
    required this.more,
    required this.done,
    required this.now,
    required this.last,
  });

  final String title;
  final String? more;
  final bool done, now, last;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme, more = this.more;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? Tones.shared : Tones.surface,
                  border: Border.all(
                    width: now && !done ? 8 : 3,
                    color: done
                        ? Tones.shared
                        : now
                        ? Tones.them
                        : const Color(0xFFC4D1CF),
                  ),
                ),
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: Tones.surface,
                      )
                    : null,
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 3,
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    color: done ? const Color(0xFFBFE3D3) : Tones.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2, bottom: last ? 6 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: done || now
                        ? text.titleMedium
                        : text.bodyLarge!.copyWith(
                            height: 1.35,
                            color: Tones.inkSoft,
                          ),
                  ),
                  if (more != null)
                    Text(
                      more,
                      style: text.bodyMedium!.copyWith(
                        fontSize: 16,
                        color: Tones.themText,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

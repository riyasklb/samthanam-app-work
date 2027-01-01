import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/help.dart';
import '../data/lawyers.dart';
import '../theme.dart';
import '../widgets/look.dart';
import '../widgets/sheet.dart';
import '../words.dart';
import 'lawyers_view.dart' show LawyerRow;

/// What has been filled in so far. It outlives the page, so nothing is lost
/// when the person has to sign in halfway.
class BookingDraft {
  BookingDraft({
    required this.lawyer,
    required this.note,
    this.age,
    this.gender,
  });

  final Lawyer lawyer;
  String note;
  DateTime? day;
  (int hour, int minute)? time;
  int? age;
  Gender? gender;

  DateTime? get when {
    final day = this.day, time = this.time;
    return day == null || time == null
        ? null
        : DateTime(day.year, day.month, day.day, time.$1, time.$2);
  }
}

/// Asking a lawyer for a time. Four taps for most people: a day, a time, and
/// the first time their age and gender, which lawyers need.
class BookingView extends StatefulWidget {
  const BookingView({
    super.key,
    required this.words,
    required this.draft,
    required this.busy,
    required this.sample,
    required this.waterHeight,
    required this.onAsk,
    required this.onBack,
  });

  final Words words;
  final BookingDraft draft;
  final bool busy, sample;
  final double waterHeight;
  final VoidCallback onAsk, onBack;

  @override
  State<BookingView> createState() => _BookingViewState();
}

class _BookingViewState extends State<BookingView> {
  static const _times = [(10, 0), (11, 30), (15, 0), (17, 0)];

  final _scroll = ScrollController();
  final _timeKey = GlobalKey(), _noteKey = GlobalKey();
  final _youKey = GlobalKey();
  late final _note = TextEditingController(text: _d.note);
  late final _age = TextEditingController(text: _d.age?.toString());
  bool _needTime = false, _needNote = false, _needYou = false;

  BookingDraft get _d => widget.draft;

  @override
  void dispose() {
    _scroll.dispose();
    _note.dispose();
    _age.dispose();
    super.dispose();
  }

  /// The next days a lawyer could have time, from tomorrow. Not Sundays.
  late final _daysAhead = () {
    final now = DateTime.now();
    return [
      for (var i = 1; i <= 12; i++) DateTime(now.year, now.month, now.day + i),
    ].where((day) => day.weekday != DateTime.sunday).toList();
  }();

  void _ask() {
    final age = _d.age ?? 0;
    final needTime = _d.when == null;
    final needYou = _d.gender == null || age < 10 || age > 110;
    final needNote = _d.note.trim().isEmpty;
    if (needTime || needNote || needYou) {
      HapticFeedback.lightImpact();
      setState(() {
        _needTime = needTime;
        _needNote = needNote;
        _needYou = needYou;
      });
      final where =
          (needTime
                  ? _timeKey
                  : needNote
                  ? _noteKey
                  : _youKey)
              .currentContext;
      if (where != null) {
        Scrollable.ensureVisible(
          where,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          alignment: 0.1,
        );
      }
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    widget.onAsk();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.words;
    final text = Theme.of(context).textTheme;
    final large = MediaQuery.textScalerOf(context).scale(16) > 20;
    Widget care(String line) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Semantics(
        liveRegion: true,
        child: Text(line, style: text.bodyMedium!.copyWith(color: Tones.care)),
      ),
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
        children: [
          WaterTitle(w.askTime, announce: true),
          if (widget.sample) WaterLine(w.sample, care: true),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LawyerRow(words: w, lawyer: _d.lawyer, circle: Tones.sharedTint),
            const SizedBox(height: 16),
            SheetHeading(w.whichDay, key: _timeKey),
            SizedBox(
              // Grows with the text.
              height: MediaQuery.textScalerOf(context).scale(66) + 24,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: _daysAhead.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, i) => _day(_daysAhead[i], i == 0),
              ),
            ),
            const SizedBox(height: 22),
            SheetHeading(w.whatTime),
            for (var i = 0; i < _times.length; i += large ? 1 : 2) ...[
              if (i > 0) const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _time(_times[i])),
                  if (!large) ...[
                    const SizedBox(width: 10),
                    Expanded(child: _time(_times[i + 1])),
                  ],
                ],
              ),
            ],
            if (_needTime) care(w.needDay),
            const SizedBox(height: 26),
            SheetHeading(
              w.tellLawyer,
              key: _noteKey,
              more: _d.note.trim().isEmpty ? null : w.tellLawyerWhy,
            ),
            TextField(
              controller: _note,
              minLines: 3,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              style: text.bodyLarge,
              decoration: fieldLook(context),
              onChanged: (note) => setState(() {
                _d.note = note;
                _needNote = false;
              }),
            ),
            if (_needNote) care(w.needNote),
            const SizedBox(height: 26),
            SheetHeading(w.aboutYou, key: _youKey),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: large ? 190 : 140,
                child: TextField(
                  controller: _age,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  style: text.titleMedium,
                  decoration: fieldLook(context, label: w.age),
                  onChanged: (age) => setState(() {
                    _d.age = int.tryParse(age);
                    _needYou = false;
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (large)
              for (final gender in Gender.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _who(gender),
                )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final gender in Gender.values) ...[
                      if (gender.index > 0) const SizedBox(width: 10),
                      Expanded(child: _who(gender)),
                    ],
                  ],
                ),
              ),
            if (_needYou) care(w.needAge),
          ],
        ),
      ),
      bottom: BottomAction(
        label: w.askTime,
        busy: widget.busy,
        onPressed: _ask,
      ),
    );
  }

  Widget _who(Gender gender) => Choice(
    chosen: _d.gender == gender,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
    onTap: () => setState(() {
      _d.gender = gender;
      _needYou = false;
    }),
    child: Center(
      heightFactor: 1,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          widget.words.gender(gender),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    ),
  );

  Widget _day(DateTime day, bool first) {
    final w = widget.words;
    final text = Theme.of(context).textTheme;
    final tomorrow = first && day.difference(DateTime.now()).inHours < 24;
    return Choice(
      chosen: _d.day == day,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _d.day = day;
          _needTime = false;
        });
      },
      child: MergeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              tomorrow ? w.tomorrow : w.weekday(day),
              style: text.bodyMedium!.copyWith(fontSize: 16, height: 1.3),
            ),
            Text(
              '${day.day}',
              style: text.titleMedium!.copyWith(fontSize: 24, height: 1.2),
            ),
            Text(
              w.month(day),
              style: text.bodySmall!.copyWith(
                height: 1.3,
                color: Tones.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _time((int, int) time) => Choice(
    chosen: _d.time == time,
    onTap: () {
      HapticFeedback.selectionClick();
      setState(() {
        _d.time = time;
        _needTime = false;
      });
    },
    child: Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: Text(
        widget.words.time(DateTime(2026, 1, 1, time.$1, time.$2)),
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    ),
  );
}

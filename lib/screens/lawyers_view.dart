import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/lawyers.dart';
import '../data/mediator.dart';
import '../theme.dart';
import '../widgets/legal_aid.dart';
import '../widgets/look.dart';
import '../widgets/sheet.dart';
import '../widgets/stillness.dart';
import '../words.dart';

/// If they don't agree: lawyers near the person. No sign-in to look.
///
/// The place is asked for once, with one tap, and remembered.
class LawyersView extends StatefulWidget {
  const LawyersView({
    super.key,
    required this.words,
    required this.finder,
    required this.kind,
    required this.inKerala,
    required this.place,
    required this.waterHeight,
    required this.onPlace,
    required this.onLooking,
    required this.onBack,
    this.onChosen,
  });

  final Words words;
  final LawyerFinder finder;
  final Kind kind;

  /// Outside Kerala we ask for a pincode instead of a district.
  final bool inKerala;
  final Place? place;
  final double waterHeight;
  final ValueChanged<Place> onPlace;

  /// The water moves faster while we look.
  final ValueChanged<bool> onLooking;
  final VoidCallback onBack;

  /// Null while there is nothing to do with a lawyer but read about them.
  final ValueChanged<Lawyer>? onChosen;

  @override
  State<LawyersView> createState() => LawyersViewState();
}

class LawyersViewState extends State<LawyersView> implements StepsBack {
  final _scroll = ScrollController();
  late Place? _place = widget.place;
  bool _choosing = false;

  /// A pincode that doesn't exist, kept so it can be put right.
  String? _wrong;
  LawyerList? _list;
  LawyerTrouble? _trouble;

  /// More of the others, loaded a page at a time.
  final _extra = <Lawyer>[];
  int _pages = 1;
  bool _hasMore = false, _loadingMore = false;

  /// Goes up with each search, so a late answer to an old one is ignored.
  int _search = 0;

  @override
  void initState() {
    super.initState();
    final place = _place;
    _choosing = place == null;
    // The water belongs to the screen around this one, which is still building.
    if (place != null) scheduleMicrotask(() => _look(place));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Closes the choice of place, if it is open over a list. True if it did.
  @override
  bool goBack() {
    if (!_choosing || (_list == null && _trouble == null)) return false;
    setState(() {
      _choosing = false;
      _wrong = null;
    });
    return true;
  }

  void _choose(Place place) {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    _look(place);
  }

  Future<void> _look(Place place) async {
    if (!mounted) return;
    final search = ++_search;
    bool old() => !mounted || search != _search;
    setState(() {
      _place = place;
      _wrong = null;
      _choosing = false;
      _list = null;
      _trouble = null;
      _extra.clear();
      _pages = 1;
      _loadingMore = false;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    widget.onLooking(true);
    try {
      final list = await widget.finder.around(place, widget.kind);
      if (old()) return;
      // Remembered only once we know it is a real place.
      widget.onPlace(place);
      setState(() {
        _list = list;
        _hasMore = list.hasMore;
      });
    } on LawyerException catch (e) {
      if (old()) return;
      setState(() {
        if (e.trouble == LawyerTrouble.unknownPincode) {
          _wrong = place.pincode;
          _choosing = true;
        } else {
          _trouble = e.trouble;
        }
      });
    }
    widget.onLooking(false);
  }

  Future<void> _more() async {
    final place = _place!, search = _search;
    setState(() => _loadingMore = true);
    try {
      final next = await widget.finder.more(place, _pages);
      if (!mounted || search != _search) return;
      final shown = {
        for (final l in _list!.handleThis.followedBy(_list!.others)) l.id,
        for (final l in _extra) l.id,
      };
      setState(() {
        _pages++;
        _hasMore = next.hasMore;
        _extra.addAll(next.lawyers.where((l) => shown.add(l.id)));
      });
    } on LawyerException catch (e) {
      if (!mounted || search != _search) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.words.lawyerTrouble(e.trouble))),
      );
    }
    if (mounted) setState(() => _loadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.words, list = _list, trouble = _trouble;
    final place = _place;
    final text = Theme.of(context).textTheme;
    final empty =
        list != null && list.handleThis.isEmpty && list.others.isEmpty;

    final String line;
    if (_choosing) {
      line = widget.inKerala ? w.where : w.wherePincode;
    } else if (trouble != null) {
      line = w.lawyerTrouble(trouble);
    } else if (list == null) {
      line = w.looking;
    } else {
      line = empty ? w.nobody : w.within(list.total, list.withinKm);
    }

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
          if (!_choosing && place != null) ...[
            const SizedBox(width: 10),
            Flexible(
              child: WaterButton(
                label: w.lookingIn(place),
                icon: Icons.place_rounded,
                hint: w.otherPlace,
                onPressed: () => setState(() {
                  _choosing = true;
                  if (_scroll.hasClients) _scroll.jumpTo(0);
                }),
              ),
            ),
          ],
        ],
      ),
      titleBlock: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WaterTitle(w.seeLawyer, announce: true),
          const SizedBox(height: 2),
          Semantics(
            liveRegion: true,
            child: Text(
              line,
              style: text.bodyMedium!.copyWith(
                color: trouble != null && !_choosing
                    ? Tones.onWaterCare
                    : Tones.onWaterSoft,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: _choosing
            ? _PlaceChoice(
                words: w,
                inKerala: widget.inKerala,
                chosen: place,
                wrong: _wrong,
                onChosen: _choose,
              )
            : trouble != null || empty
            ? _Nothing(
                words: w,
                message: empty ? w.nobodyMore : null,
                onRetry: empty ? null : () => _look(place!),
                onOther: () => setState(() => _choosing = true),
              )
            : list == null
            ? const _Waiting()
            : _found(list),
      ),
      bottom: _choosing && MediaQuery.viewInsetsOf(context).bottom > 0
          ? const SizedBox.shrink() // Room for the keyboard.
          : LegalAidBar(words: w),
    );
  }

  Widget _found(LawyerList list) {
    final w = widget.words;
    final text = Theme.of(context).textTheme;
    final others = [...list.others, ..._extra];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (list.handleThis.isNotEmpty) ...[
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFEBF6F1),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _heading(w.handleThis),
                  _rows(
                    list.handleThis,
                    const Color(0xFFCBE3D8),
                    Tones.surface,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
        if (others.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _heading(list.handleThis.isEmpty ? w.nearby : w.othersNearby),
                _rows(others, Tones.line, Tones.sharedTint),
              ],
            ),
          ),
          if (_hasMore)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: _loadingMore
                  ? const SizedBox(
                      height: 52,
                      child: Center(
                        child: SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Tones.shared,
                          ),
                        ),
                      ),
                    )
                  : TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFE8EFF0),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: _more,
                      child: Text(w.showMore),
                    ),
            ),
        ],
        const SizedBox(height: 16),
        Text(
          w.listNote,
          textAlign: TextAlign.center,
          style: text.bodySmall!.copyWith(color: Tones.inkQuiet),
        ),
      ],
    );
  }

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium!.copyWith(fontSize: 20),
      ),
    ),
  );

  Widget _rows(List<Lawyer> lawyers, Color line, Color circle) => Column(
    children: [
      for (final (i, lawyer) in lawyers.indexed) ...[
        if (i > 0) Divider(height: 1, color: line, indent: 66),
        LawyerRow(
          words: widget.words,
          lawyer: lawyer,
          circle: circle,
          onTap: widget.onChosen == null
              ? null
              : () => widget.onChosen!(lawyer),
        ),
      ],
    ],
  );
}

/// One lawyer. Only what they have really told Lejit: nothing is made up for
/// the ones who left it empty.
class LawyerRow extends StatelessWidget {
  const LawyerRow({
    super.key,
    required this.words,
    required this.lawyer,
    required this.circle,
    this.onTap,
  });

  final Words words;
  final Lawyer lawyer;
  final Color circle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final areas = words.areas(lawyer), years = lawyer.years;
    final where = [
      if (lawyer.city.isNotEmpty) words.town(lawyer.city),
      if (years != null) words.years(years),
    ].join(', ');
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        hint: onTap == null ? null : words.askTime,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: circle,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      initials(lawyer.name),
                      textScaler: TextScaler.noScaling,
                      style: text.titleMedium!.copyWith(
                        fontSize: 19,
                        height: 1.1,
                        color: Tones.deep,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lawyer.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium,
                      ),
                      if (areas.isNotEmpty)
                        Text(
                          areas,
                          style: text.bodyMedium!.copyWith(
                            fontSize: 16,
                            color: Tones.sharedText,
                          ),
                        ),
                      if (where.isNotEmpty)
                        Text(
                          where,
                          style: text.bodyMedium!.copyWith(
                            fontSize: 16,
                            color: Tones.inkSoft,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onTap != null)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Tones.inkQuiet,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "AK" for "Adv. Anitha K. Menon".
String initials(String name) {
  final words = name
      .replaceAll(
        RegExp(
          r'\b(adv|advocate|dr|mr|mrs|ms|smt|sri)\b\.?',
          caseSensitive: false,
        ),
        ' ',
      )
      .split(RegExp(r'[\s.,&]+'))
      .where((word) => word.isNotEmpty)
      .take(2);
  return words.map((word) => word.characters.first.toUpperCase()).join();
}

/// One tap on a district, or a pincode that searches by itself at six digits.
class _PlaceChoice extends StatelessWidget {
  const _PlaceChoice({
    required this.words,
    required this.inKerala,
    required this.chosen,
    required this.wrong,
    required this.onChosen,
  });

  final Words words;
  final bool inKerala;
  final Place? chosen;

  /// A pincode that wasn't found.
  final String? wrong;
  final ValueChanged<Place> onChosen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final names = districts.keys.toList();
    // Large text needs the whole width.
    final across = MediaQuery.textScalerOf(context).scale(17) > 21 ? 1 : 2;

    Widget tile(String name) {
      final on = chosen?.district == name;
      return Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? Tones.sharedTint : const Color(0xFFE8EFF0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              width: 2,
              color: on ? Tones.shared : const Color(0xFFE8EFF0),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChosen(Place.district(name)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 54),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  heightFactor: 1,
                  // Shrinks rather than break a long name on a small phone.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      words.town(name),
                      style: text.bodyMedium!.copyWith(height: 1.3),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (inKerala) ...[
          for (var i = 0; i < names.length; i += across) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + across; j++) ...[
                    if (j > i) const SizedBox(width: 10),
                    Expanded(
                      child: j < names.length
                          ? tile(names[j])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),
          Text(
            words.orPincode,
            style: text.bodyMedium!.copyWith(color: Tones.inkSoft),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          initialValue: wrong,
          autofocus: !inKerala || wrong != null,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.postalCode],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          style: text.titleMedium!.copyWith(fontSize: 22, letterSpacing: 2),
          scrollPadding: const EdgeInsets.all(40),
          decoration: fieldLook(
            context,
            hint: words.pincode,
            error: wrong == null
                ? null
                : words.lawyerTrouble(LawyerTrouble.unknownPincode),
            before: const Icon(Icons.place_outlined, color: Tones.inkQuiet),
          ),
          onChanged: (typed) {
            if (Place.isPincode(typed)) onChosen(Place.pincode(typed));
          },
        ),
      ],
    );
  }
}

/// The shape of the list, breathing slowly, until it arrives.
class _Waiting extends StatefulWidget {
  const _Waiting();

  @override
  State<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends State<_Waiting>
    with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!prefersStillness(context)) {
      _breath.repeat(reverse: true, min: 0.45, max: 1);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE3EBEB),
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _breath,
        child: Column(
          children: [
            for (final width in const [168.0, 132.0, 190.0, 148.0, 120.0])
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 13, 4, 13),
                child: Row(
                  children: [
                    bar(52, 52),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(width, 17),
                        const SizedBox(height: 10),
                        bar(width * 0.6, 13),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Nobody there, or no answer. Always with a way on.
class _Nothing extends StatelessWidget {
  const _Nothing({
    required this.words,
    required this.message,
    required this.onRetry,
    required this.onOther,
  });

  final Words words;
  final String? message;
  final VoidCallback? onRetry;
  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) {
    final message = this.message, onRetry = this.onRetry;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (message != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
            child: Text(message, style: Theme.of(context).textTheme.bodyLarge),
          ),
        if (onRetry != null) ...[
          FilledButton(onPressed: onRetry, child: Text(words.tryAgain)),
          const SizedBox(height: 6),
          TextButton(onPressed: onOther, child: Text(words.otherPlace)),
        ] else
          FilledButton(onPressed: onOther, child: Text(words.otherPlace)),
      ],
    );
  }
}

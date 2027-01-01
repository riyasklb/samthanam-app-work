import 'mediator.dart';

/// The districts of Kerala, south to north, with the pincode of the town at
/// the centre of each. The names on the left are used to save the choice.
const districts = {
  'Thiruvananthapuram': '695001',
  'Kollam': '691001',
  'Pathanamthitta': '689645',
  'Alappuzha': '688001',
  'Kottayam': '686001',
  'Idukki': '685603',
  'Ernakulam': '682011',
  'Thrissur': '680001',
  'Palakkad': '678001',
  'Malappuram': '676505',
  'Kozhikode': '673001',
  'Wayanad': '673121',
  'Kannur': '670001',
  'Kasaragod': '671121',
};

/// Where to look for a lawyer: a district, or a pincode the person typed.
class Place {
  const Place.pincode(this.pincode) : district = null;
  Place.district(String this.district) : pincode = districts[district]!;

  final String pincode;
  final String? district;

  String encode() => district ?? pincode;

  static Place? decode(String? saved) {
    if (saved == null) return null;
    if (districts.containsKey(saved)) return Place.district(saved);
    return isPincode(saved) ? Place.pincode(saved) : null;
  }

  static bool isPincode(String text) => RegExp(r'^[1-9]\d{5}$').hasMatch(text);
}

/// What we show about a lawyer. The service sends much more than this, and the
/// rest is dropped as soon as it arrives.
class Lawyer {
  const Lawyer({
    required this.id,
    required this.name,
    this.account = '',
    this.city = '',
    this.areas = const [],
    this.years,
  });

  final String id, name, city;

  /// The account a request goes to. [id] is only their page in the list.
  final String account;

  /// As the service writes them: "Family lawyer".
  final List<String> areas;

  /// Null when the lawyer hasn't said.
  final int? years;
}

/// The lawyers around a place.
class LawyerList {
  const LawyerList({
    required this.handleThis,
    required this.others,
    required this.total,
    required this.withinKm,
    required this.hasMore,
  });

  /// Those who say they take this kind of dispute, nearest first.
  final List<Lawyer> handleThis;

  /// Others nearby. Those who have given their experience come first.
  final List<Lawyer> others;
  final int total, withinKm;
  final bool hasMore;
}

/// Why there is no list.
enum LawyerTrouble { offline, service, unknownPincode }

class LawyerException implements Exception {
  const LawyerException(this.trouble);
  final LawyerTrouble trouble;
}

abstract interface class LawyerFinder {
  /// Throws [LawyerException] when it can't answer.
  Future<LawyerList> around(Place place, Kind kind);

  /// The next others, after [page] pages of them.
  Future<({List<Lawyer> lawyers, bool hasMore})> more(Place place, int page);
}

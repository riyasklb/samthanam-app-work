/// Phones report loudness on different scales, so this learns the range as the
/// person speaks and gives back 0 to 1.
class Loudness {
  double _quiet = double.infinity, _loud = double.negativeInfinity;

  double call(double level) {
    if (!level.isFinite) return 0;
    if (level < _quiet) _quiet = level;
    if (level > _loud) _loud = level;
    // Too little difference so far to say anything but "quiet".
    if (_loud - _quiet < 2) return 0;
    return (level - _quiet) / (_loud - _quiet);
  }
}

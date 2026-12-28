/// Whether there is enough here for the AI to work with.
enum Clarity { enough, tooShort, unclear }

/// The Lejit AI service needs at least this much.
const minStory = 50;

/// Random letters used to come back as a serious-looking settlement. Ask
/// instead of sending them.
Clarity clarityOf(String story) {
  final text = story.trim();
  if (text.isEmpty) return Clarity.tooShort;
  final words = RegExp(
    '[a-z]+',
  ).allMatches(text.toLowerCase()).map((m) => m[0]!).toList();
  final odd = words.where(
    (w) =>
        w.length > 2 &&
        (!RegExp('[aeiouy]').hasMatch(w) ||
            RegExp('[^aeiouy]{5,}').hasMatch(w)),
  );
  final letters = RegExp('[a-zA-Z\u0900-\u0D7F]').allMatches(text).length;
  final sameKey = RegExp(r'(.)\1{5,}').hasMatch(text);
  if (sameKey || letters < text.length / 3 || odd.length > words.length / 4) {
    return Clarity.unclear;
  }
  return text.length < minStory ? Clarity.tooShort : Clarity.enough;
}

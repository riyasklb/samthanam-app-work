import 'package:flutter_test/flutter_test.dart';
import 'package:samadhanam/words.dart';

void main() {
  test('the notice holds the story, the steps and the name', () {
    final letter = const Words(ml: false).noticeLetter(
      from: 'Anil Kumar',
      on: DateTime(2026, 12, 31),
      story: 'He kept my deposit.',
      steps: ['Return it.'],
    );
    for (final part in [
      '31 December 2026',
      'From: Anil Kumar',
      'He kept my deposit.',
      '1. Return it.',
    ]) {
      expect(letter.contains(part), true);
    }
  });

  test('times are said the way people say them', () {
    const ml = Words(ml: true), en = Words(ml: false);
    expect(ml.time(DateTime(2027, 1, 1, 11, 30)), 'രാവിലെ 11:30');
    expect(ml.time(DateTime(2027, 1, 1, 15)), 'ഉച്ചകഴിഞ്ഞ് 3:00');
    expect(en.time(DateTime(2027, 1, 1, 17)), '5:00 pm');
    expect(ml.weekday(DateTime(2027, 1, 21)), 'വ്യാഴം');
  });
}

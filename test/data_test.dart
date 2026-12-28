import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:samadhanam/data/clarity.dart';
import 'package:samadhanam/data/example.dart';
import 'package:samadhanam/data/lejit_mediator.dart';
import 'package:samadhanam/data/loudness.dart';
import 'package:samadhanam/data/mediator.dart';
import 'package:samadhanam/data/word_file.dart';

/// Shaped like a real answer from Lejit's `/mediate`.
const answer = {
  'mediation_id': 'x',
  'summary': 'Party 1 left the flat on 14 August 2026. Party 2 kept ₹60,000.',
  'interests':
      'Party 1 (tenant):\n- wants the deposit soon\nParty 2 (landlord):\n- wants the painting cost covered',
  'settlement':
      '- **Low figure:** Party 2 returns ₹48,000 by 15 January 2027.\n'
      '- If Party 2 shows no bill, Party 1 also gets ₹12,000.\n\n'
      '3. Both sign.',
  'considerations': '**Mediator Considerations**:\n- Check the rent agreement.',
  'references': [
    {'id': '1', 'title': 'A v. B', 'court': 'Kerala High Court'},
    {'id': '2', 'title': null, 'court': null},
  ],
};

void main() {
  test('random letters are not sent to the AI', () {
    expect(
      clarityOf(
        'fhsbv fv fsvhbfsdhvbfhedsbvc beshjvdb cvh cds. djchds jhc wdhc jwd dchjdsc',
      ),
      Clarity.unclear,
    );
    expect(clarityOf('${'a' * 60} b'), Clarity.unclear);
    expect(clarityOf('1234567890 ' * 6), Clarity.unclear);
  });

  test('ordinary words are understood, in both languages', () {
    for (final ml in [true, false]) {
      expect(clarityOf(Example.story(ml: ml)), Clarity.enough);
    }
    expect(
      clarityOf(
        'Ente veedinte vaadaka deposit thirichu thannilla, randu maasam aayi.',
      ),
      Clarity.enough,
    );
    expect(
      clarityOf(
        'KSFE and my NBFC both say I missed two EMI payments on the loan.',
      ),
      Clarity.enough,
    );
    expect(clarityOf('He owes me money'), Clarity.tooShort);
    expect(clarityOf('  '), Clarity.tooShort);
  });

  test('the request is what the Lejit service accepts', () {
    for (final ml in [true, false]) {
      final body = requestBody(
        Dispute(
          story: 'x' * 6000,
          kind: Kind.business,
          state: 'Kerala',
          malayalam: ml,
        ),
      );
      expect(body['case_description']!.length <= maxStory, true);
      expect(body['case_description']!.contains('malayalam'), ml);
      expect(body['dispute_type'], 'Commercial');
      expect(body['jurisdiction'], 'Kerala');
    }
    // The service hides capitalised words as names.
    expect(
      LejitMediator.malayalamNote,
      LejitMediator.malayalamNote.toLowerCase(),
    );
  });

  test('an answer becomes plain steps that name each side', () {
    final s = readAnswer(answer, malayalam: false);
    expect(s.steps, [
      'Low figure: The landlord returns ₹48,000 by 15 January 2027.',
      'If the landlord shows no bill, the tenant also gets ₹12,000.',
      'Both sign.',
    ]);
    expect(
      s.summary,
      'The tenant left the flat on 14 August 2026. The landlord kept ₹60,000.',
    );
    expect(s.care, 'Check the rent agreement.');
    expect(s.cases, ['A v. B, Kerala High Court']);
    expect(s.money, null);
    expect(s.inWrongLanguage, false);
    expect(readAnswer(answer, malayalam: true).inWrongLanguage, true);
  });

  test('two people with the same role stay apart', () {
    final s = readAnswer({
      'interests': 'Party 1 (brother):\nParty 2 (brother):',
      'settlement': 'Party 1 pays Party 2.',
    }, malayalam: false);
    expect(s.steps, ['Party 1 pays Party 2.']);
  });

  test('an answer without headings is still shown', () {
    final s = readAnswer({'summary': 'Pay in two parts.'}, malayalam: false);
    expect(s.steps, ['Pay in two parts.']);
    expect(s.summary, '');
  });

  test('an empty answer is a failure, not a blank screen', () {
    expect(
      () => readAnswer({'summary': ' ', 'settlement': '**'}, malayalam: true),
      throwsA(isA<MediatorException>()),
    );
  });

  test('the last suggestion survives being saved and read back', () {
    for (final s in [
      Example.answer(ml: true),
      readAnswer(answer, malayalam: true),
    ]) {
      expect(Suggestion.decode(s.encode())!.encode(), s.encode());
    }
    expect(Suggestion.decode('{broken'), null);
    expect(Suggestion.decode('{"steps": 4}'), null);
    expect(Suggestion.decode(null), null);
  });

  test('the Word file holds the text', () {
    final bytes = wordFile(
      title: 'ഇങ്ങനെ തീർക്കാം',
      note: 'A & B <c>',
      sections: [
        (title: 'One', lines: ['x'], numbered: true),
      ],
    );
    expect(bytes.sublist(0, 2), [0x50, 0x4B]);
    final text = utf8.decode(bytes, allowMalformed: true);
    expect(text.contains('ഇങ്ങനെ തീർക്കാം'), true);
    expect(text.contains('A &amp; B &lt;c&gt;'), true);
    expect(text.contains('1. x'), true);
  });

  test('loudness learns the range of each phone', () {
    for (final (quiet, loud) in [(-2.0, 10.0), (-60.0, -10.0)]) {
      final l = Loudness();
      expect(l(quiet), 0.0);
      expect(l(loud), 1.0);
      expect(l((quiet + loud) / 2), 0.5);
      expect(l(double.nan), 0.0);
    }
  });
}

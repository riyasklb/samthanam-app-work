import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:samadhanam/data/clarity.dart';
import 'package:samadhanam/data/example.dart';
import 'package:samadhanam/data/help.dart';
import 'package:samadhanam/data/lawyers.dart';
import 'package:samadhanam/data/lejit_help.dart';
import 'package:samadhanam/data/lejit_lawyers.dart';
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

  Map<String, dynamic> firm(
    String id,
    Object? name, {
    Object? areas,
    Object? years,
    Object? city,
  }) => {
    '_id': id,
    'createdByUsername': 'user@example.com',
    'listingCity': city,
    'lawFirmDetails': {
      'lawFirmName': name,
      'specialization': areas,
      'yearsOfExperience': years,
    },
  };

  test('a lawyer is shown only with what they have given', () {
    final lawyers = readLawyers({
      'data': [
        firm('1', 'ADV. ANITHA M.', areas: ['Civil lawyer, N/A'], years: '12'),
        firm('2', 'Biju', years: 'N/A', city: 'Kottayam '),
        firm('3', '98470 12345'), // A phone number for a name.
        firm('4', null), // Only an email address.
        firm('5', 'Mini', years: '0'),
      ],
    });
    expect(lawyers.map((l) => l.name).toList(), [
      'Adv. Anitha M.',
      'Biju',
      'Mini',
    ]);
    expect(lawyers[0].areas, ['Civil lawyer']);
    expect(lawyers[0].years, 12);
    expect(lawyers[1].years, null);
    expect(lawyers[1].city, 'Kottayam');
    expect(lawyers[2].years, null);
  });

  test('nobody is listed twice', () {
    final list = readList(
      fitting: {
        'data': [firm('1', 'Anitha')],
      },
      nearby: {
        'data': [firm('1', 'Anitha'), firm('2', 'Biju')],
        'near': {'found': true, 'radiusKm': 100},
        'pagination': {'total': 30, 'page': 1, 'pages': 3},
      },
    );
    expect(list.handleThis.map((l) => l.id).toList(), ['1']);
    expect(list.others.map((l) => l.id).toList(), ['2']);
    expect((list.total, list.withinKm, list.hasMore), (30, 100, true));
  });

  test('a pincode that is not there is said plainly', () {
    expect(
      () => readList(
        fitting: null,
        nearby: {
          'near': {'found': false},
        },
      ),
      throwsA(isA<LawyerException>()),
    );
  });

  test('the place survives being saved', () {
    expect(districts.length, 14);
    expect(districts.values.every(Place.isPincode), true);
    expect(Place.decode('Wayanad')!.pincode, '673121');
    expect(Place.decode('682011')!.district, null);
    expect(Place.decode('012345'), null);
    expect(Place.decode(null), null);
  });

  test('a suggestion saved by the first version still opens', () {
    final old = jsonDecode(Example.answer(ml: true).encode()) as Map
      ..remove('kind')
      ..remove('state');
    expect(Suggestion.decode(jsonEncode(old))!.kind, Kind.civil);
  });

  test('a case number can be copied with spaces and hyphens', () {
    expect(cleanCnr('klek-0100 1234/2026'), 'KLEK010012342026');
  });

  test('a court case and a visit survive being saved', () {
    final court = CourtCase(
      cnr: 'KLEK010012342026',
      court: 'Munsiff Court',
      stage: CourtStage.hearing,
      next: DateTime(2027, 1, 21),
      orders: [DateTime(2026, 12, 7)],
    );
    final json = jsonEncode(court.toJson());
    expect(jsonEncode(CourtCase.fromJson(jsonDecode(json))!.toJson()), json);
    expect(CourtCase.fromJson(null), null);
    final visit = Visit(lawyer: 'A', city: 'B', when: DateTime(2027, 1, 2, 11));
    expect(
      Visit.fromJson(jsonDecode(jsonEncode(visit.toJson())))!.when,
      visit.when,
    );
    expect(Visit.fromJson({'lawyer': 'A', 'when': 'soon'}), null);
  });

  test('a booking is sent in the forms Lejit reads', () {
    Map<String, String> fields(int hour, int minute) => visitFields(
      VisitRequest(
        lawyer: const Lawyer(id: 'page', account: 'account', name: 'A'),
        when: DateTime(2027, 1, 2, hour, minute),
        note: 'My deposit.',
        age: 34,
        gender: Gender.woman,
        by: const Person(mobile: '9876543210', first: 'Anil', last: 'Kumar'),
      ),
    );
    final f = fields(15, 0);
    expect(f['lawyerId'], 'account');
    expect(f['selectedDate'], '2027-01-02');
    expect(f['selectedTime'], '03:00 PM');
    expect(fields(11, 30)['selectedTime'], '11:30 AM');
    expect(fields(12, 0)['selectedTime'], '12:00 PM');
    expect(f['mobile'], '+919876543210');
    expect(f['gender'], 'Female');
  });
}

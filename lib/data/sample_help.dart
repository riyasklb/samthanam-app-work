import '../words.dart';
import 'help.dart';
import 'lawyers.dart';
import 'mediator.dart';

/// Stands in for Lejit until its services are connected. Nothing leaves the
/// phone, no SMS is sent and no lawyer is told.
///
/// Any six digits work as the code, except 000000, which shows what a wrong
/// code looks like. A case number that ends in 0000 is not found.
class SampleHelp implements LegalHelp {
  final _people = <String, Person>{};

  @override
  bool isSample(Part part, {Lawyer? lawyer}) => true;

  Future<void> _wait([int ms = 900]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  @override
  Future<bool> sendCode(String mobile) async {
    await _wait();
    return _people.containsKey(mobile);
  }

  @override
  Future<void> join(Person person) async {
    await _wait();
    _people[person.mobile] = person;
  }

  @override
  Future<Person> enter({required String mobile, required String code}) async {
    await _wait();
    final person = _people[mobile];
    if (code == '000000' || person == null) {
      throw const HelpException(HelpTrouble.wrongCode);
    }
    return person;
  }

  @override
  Future<String> writeNotice(
    Suggestion about, {
    required String said,
    required Person by,
  }) async {
    await _wait(3400);
    final w = Words(ml: about.malayalam && !about.inWrongLanguage);
    return w.noticeLetter(
      from: by.name,
      on: DateTime.now(),
      story: said.trim().isEmpty ? about.summary : said.trim(),
      steps: about.steps,
    );
  }

  @override
  Future<Opinion> explain(Suggestion about) async {
    await _wait(3400);
    final ml = about.malayalam && !about.inWrongLanguage;
    String say(String malayalam, String english) => ml ? malayalam : english;
    final contract = say(
      'ഇന്ത്യൻ കരാർ നിയമം, 1872',
      'Indian Contract Act, 1872',
    );
    if (about.isExample) {
      return Opinion(
        answer: say(
          'ചെലവിന്റെ ബിൽ ചോദിക്കാം. തർക്കമില്ലാത്ത തുക ആദ്യം തിരികെ ആവശ്യപ്പെടാം.',
          'You can ask for the bill, and ask for the undisputed part first.',
        ),
        steps: [
          say(
            'വാടക കരാറിൽ പെയിന്റിങ്ങിനെക്കുറിച്ച് എന്തുണ്ടെന്ന് നോക്കൂ.',
            'See what the rent agreement says about painting.',
          ),
          say('₹12,000-ന്റെ ബിൽ ചോദിക്കൂ.', 'Ask for the ₹12,000 bill.'),
          say(
            'മറുപടി ഇല്ലെങ്കിൽ നോട്ടീസ് അയയ്ക്കൂ.',
            'If there is no reply, send a notice.',
          ),
        ],
        laws: [contract],
      );
    }
    return Opinion(
      answer: say(
        'ആദ്യം രേഖകളും മെസേജുകളും ഒരുമിച്ചെടുക്കൂ. പിന്നെ എഴുതി ആവശ്യപ്പെടാം.',
        'Gather your papers and messages first. Then ask in writing.',
      ),
      steps: [
        say(
          'കരാറും രസീതുകളും ഫോട്ടോകളും ഒരിടത്ത് വയ്ക്കൂ.',
          'Keep agreements, receipts and photos in one place.',
        ),
        say(
          'എന്ത് വേണം, എന്നേക്ക് വേണം എന്ന് എഴുതി അറിയിക്കൂ.',
          'Write down what you want, and by when.',
        ),
        say(
          'മറുപടി ഇല്ലെങ്കിൽ ഒരു വക്കീലിനെ കാണൂ.',
          'If there is no reply, see a lawyer.',
        ),
      ],
    );
  }

  @override
  Future<CourtCase> findCase(String cnr, {required bool malayalam}) async {
    await _wait(1500);
    if (cnr.endsWith('0000')) {
      throw const HelpException(HelpTrouble.noSuchCase);
    }
    final today = DateTime.now();
    var next = DateTime(today.year, today.month, today.day + 21);
    if (next.weekday == DateTime.sunday) {
      next = DateTime(next.year, next.month, next.day + 1);
    }
    return CourtCase(
      cnr: cnr,
      court: malayalam ? 'മുൻസിഫ് കോടതി, എറണാകുളം' : 'Munsiff Court, Ernakulam',
      stage: CourtStage.hearing,
      next: next,
      orders: [
        DateTime(today.year, today.month, today.day - 24),
        DateTime(today.year, today.month, today.day - 66),
      ],
    );
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<String?> askForVisit(VisitRequest request) async {
    await _wait(1200);
    return null;
  }

  @override
  Future<VisitState?> visitState(String id) async => null;
}

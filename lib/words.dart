import 'data/help.dart';
import 'data/lawyers.dart';
import 'data/listener.dart';
import 'data/mediator.dart';

/// Every word on screen, in Malayalam and English.
class Words {
  const Words({required this.ml});

  final bool ml;
  String get code => ml ? 'ml' : 'en';
  String _(String malayalam, String english) => ml ? malayalam : english;

  String get appName => _('നേർവഴി', 'Nervazhi');

  // 1. Tell it
  String get ask => _('എന്താണ് തർക്കം?', 'What’s the dispute?');
  String get askMore => _(
    'സ്വന്തം വാക്കുകളിൽ പറയൂ. തീർക്കാനുള്ള ഒരു വഴി AI പറഞ്ഞുതരും.',
    'Say it in your own words. AI will suggest a way to settle it.',
  );
  String get danger => _(
    'അപകടത്തിലാണെങ്കിൽ ഉടൻ 112 വിളിക്കൂ. സ്ത്രീകൾക്കുള്ള ഹെൽപ്‌ലൈൻ: 181.',
    'If you’re in danger, call 112 now. Women’s helpline: 181.',
  );
  String get unclear => _(
    'ഇത് മനസ്സിലായില്ല. ആരുമായാണ് തർക്കം, എന്തിനാണ് എന്നു പറയൂ.',
    'I didn’t understand that. Tell me who it’s with and what it’s about.',
  );
  String get tooShort => _(
    'കുറച്ചുകൂടി പറയൂ. എന്താണ് സംഭവിച്ചത്, എന്താണ് വേണ്ടത്?',
    'Tell me a little more. What happened, and what do you want?',
  );
  String get boxLabel => _('എന്താണ് സംഭവിച്ചത്', 'What happened');
  String get hint => _(
    'ആരുമായാണ്? എന്താണ് സംഭവിച്ചത്? നിങ്ങൾക്ക് എന്താണ് വേണ്ടത്?',
    'Who is it with? What happened? What do you want?',
  );
  String get listening =>
      _('കേൾക്കുന്നുണ്ട്. പറഞ്ഞോളൂ.', 'I’m listening. Go ahead.');
  String get speak => _('സംസാരിക്കാം', 'Speak');
  String get done => _('കഴിഞ്ഞു', 'Done');
  String get example => _('ഉദാഹരണം', 'Example');
  String get gotIt => _('ശരി', 'Got it');
  String get state => _('സംസ്ഥാനം', 'State');
  String get suggest => _('പരിഹാരം കാണിക്കൂ', 'Suggest a settlement');
  String get last => _('കഴിഞ്ഞത്', 'Last one');
  String kind(Kind k) => switch (k) {
    Kind.civil => _('വീട്, ഭൂമി, പണം', 'Home, land, money'),
    Kind.family => _('കുടുംബം', 'Family'),
    Kind.business => _('ബിസിനസ്', 'Business'),
    Kind.police => _('പോലീസ് കേസ്', 'Police case'),
  };
  String voice(VoiceProblem p) => switch (p) {
    VoiceProblem.notAllowed => _(
      'മൈക്ക് ഉപയോഗിക്കാൻ കഴിഞ്ഞില്ല. ഫോണിന്റെ സെറ്റിങ്സിൽ അനുവദിക്കൂ, അല്ലെങ്കിൽ ടൈപ്പ് ചെയ്യൂ.',
      'I can’t use the microphone. Allow it in your phone’s settings, or type instead.',
    ),
    VoiceProblem.noLanguage => _(
      'ഈ ഫോണിൽ മലയാളം കേട്ടെഴുതാൻ കഴിയില്ല. ടൈപ്പ് ചെയ്യൂ.',
      'This phone can’t listen in English. Type instead.',
    ),
    VoiceProblem.heardNothing => _(
      'ഒന്നും കേട്ടില്ല. ഒന്നുകൂടി പറയൂ.',
      'I didn’t hear anything. Try again.',
    ),
  };

  // 2. AI works on it
  String get finding => _('ഒരു വഴി കണ്ടെത്തുന്നു', 'Finding a way through');
  String get found => _('ഒരു വഴി കണ്ടെത്തി', 'Found a way');
  List<String> get work => [
    _('നിങ്ങൾ പറഞ്ഞത് വായിക്കുന്നു', 'Reading what you said'),
    _('സമാനമായ കോടതി വിധികൾ നോക്കുന്നു', 'Looking for similar court decisions'),
    _(
      'രണ്ടുപേർക്കും ന്യായമായ വഴി എഴുതുന്നു',
      'Writing terms fair to both of you',
    ),
  ];
  String get mayTake =>
      _('ഒരു മിനിറ്റ് വരെ എടുക്കാം.', 'This can take up to a minute.');
  String get cancel => _('വേണ്ട', 'Cancel');
  String get troubleTitle => _('ഇപ്പോൾ കിട്ടിയില്ല', 'That didn’t work');
  String trouble(Trouble t) => switch (t) {
    Trouble.offline => _(
      'ഇന്റർനെറ്റ് ഉണ്ടോ എന്ന് നോക്കൂ. നിങ്ങൾ പറഞ്ഞത് ഇവിടെത്തന്നെയുണ്ട്.',
      'Check your internet connection. What you said is still here.',
    ),
    Trouble.service => _(
      'AI-ക്ക് ഇപ്പോൾ മറുപടി തരാൻ കഴിഞ്ഞില്ല. നിങ്ങൾ പറഞ്ഞത് ഇവിടെത്തന്നെയുണ്ട്.',
      'The AI couldn’t answer just now. What you said is still here.',
    ),
  };
  String get tryAgain => _('വീണ്ടും ശ്രമിക്കൂ', 'Try again');
  String get goBack => _('തിരികെ പോകാം', 'Go back');

  // 3. The settlement
  String get change => _('മാറ്റം വരുത്താം', 'Change what I said');
  String get settle => _('ഇങ്ങനെ തീർക്കാം', 'A way to settle this');
  String get exampleNote => _(
    'ഇതൊരു ഉദാഹരണമാണ്. നിങ്ങളുടെ തർക്കമല്ല.',
    'This is an example, not your dispute.',
  );
  String get otherLanguage => _(
    'AI ഇത്തവണ ഇംഗ്ലീഷിലാണ് മറുപടി തന്നത്.',
    'The AI answered in another language this time.',
  );
  String get couldGet => _('തിരികെ കിട്ടാവുന്നത്', 'You could get back');
  String get notDisputed => _('തർക്കമില്ല', 'Not disputed');
  String get dependsOnBill => _('ബില്ലനുസരിച്ച്', 'Depends on the bill');
  String get understood => _('മനസ്സിലാക്കിയത്', 'What I understood');
  String get why => _('എന്തുകൊണ്ട് ഇങ്ങനെ?', 'Why this?');
  String get cases =>
      _('നോക്കിയ കോടതി വിധികൾ:', 'Court decisions it looked at:');
  String get care => _('ശ്രദ്ധിക്കേണ്ടത്', 'Keep in mind');
  String get lawyer => _(
    'ഒപ്പിടുന്നതിനു മുമ്പ് ഒരു വക്കീലിനെ കാണിക്കൂ. സൗജന്യ നിയമസഹായത്തിന് 15100 വിളിക്കാം.',
    'Show this to a lawyer before you sign. For free legal aid, call 15100.',
  );
  String get send => _('മറ്റേയാൾക്ക് അയയ്ക്കാം', 'Send to the other person');
  String get word => _('Word ഫയലായി എടുക്കാം', 'Download as Word');
  String get byAi => _(
    'AI എഴുതിയതാണ്. നിയമോപദേശമല്ല.',
    'Written by AI. It isn’t legal advice.',
  );
  String get delete => _('ഫോണിൽ നിന്ന് മായ്ക്കാം', 'Delete from this phone');
  String get deleteAsk => _('ഈ പരിഹാരം മായ്ക്കണോ?', 'Delete this suggestion?');
  String get deleteYes => _('മായ്ക്കൂ', 'Delete');
  String get couldNotShare => _(
    'അയയ്ക്കാൻ കഴിഞ്ഞില്ല. വീണ്ടും ശ്രമിക്കൂ.',
    'I couldn’t share that. Try again.',
  );
  String get sendIntro => _(
    'നമ്മുടെ തർക്കം ഇങ്ങനെ തീർക്കാമെന്ന് തോന്നുന്നു. നിങ്ങൾക്ക് എന്ത് തോന്നുന്നു?',
    'I think we could settle our dispute like this. What do you think?',
  );
  String get fileName => _('Nervazhi pariharam', 'Nervazhi settlement');

  // If they don't agree
  String get ifNot =>
      _('അവർ സമ്മതിച്ചില്ലെങ്കിൽ?', 'What if they don’t agree?');
  String get seeLawyer => _('വക്കീലിനെ കാണാം', 'Find a lawyer');
  String get seeLawyerMore =>
      _('അടുത്തുള്ളവരെ കണ്ടെത്താം', 'See who is near you');
  String get freeAid => _('സൗജന്യ നിയമസഹായം', 'Free legal aid');
  String get freeAidMore =>
      _('സർക്കാരിന്റെ 15100 വിളിക്കാം', 'Call the government’s 15100');
  String get callAid => _('15100 വിളിക്കാം', 'Call 15100');
  String get aidNote =>
      _('സർക്കാരിന്റെ സൗജന്യ നിയമസഹായം', 'Free legal aid from the government');
  String get couldNotCall => _(
    'ഇവിടെ നിന്ന് വിളിക്കാൻ കഴിഞ്ഞില്ല. ഫോണിൽ 15100 ഡയൽ ചെയ്യൂ.',
    'I couldn’t start the call. Dial 15100 on your phone.',
  );

  // Lawyers
  String get back => _('തിരികെ', 'Back');
  String get where => _('നിങ്ങളുടെ ജില്ല ഏതാണ്?', 'Which district are you in?');
  String get wherePincode =>
      _('നിങ്ങളുടെ പിൻകോഡ് എഴുതൂ.', 'Enter your pincode.');
  String get orPincode =>
      _('അല്ലെങ്കിൽ പിൻകോഡ് എഴുതാം', 'Or enter your pincode');
  String get pincode => _('6 അക്ക പിൻകോഡ്', '6-digit pincode');
  String get looking =>
      _('അടുത്തുള്ളവരെ തിരയുന്നു…', 'Looking for lawyers near you…');
  String within(int total, int km) => ml
      ? '$km കി.മീ.-നുള്ളിൽ ${grouped(total)} വക്കീലന്മാരുണ്ട്.'
      : '${grouped(total)} ${total == 1 ? 'lawyer' : 'lawyers'} within $km km.';
  String get handleThis =>
      _('ഇത്തരം തർക്കം നോക്കുന്നവർ', 'They take disputes like yours');
  String get nearby => _('അടുത്തുള്ള വക്കീലന്മാർ', 'Lawyers near you');
  String get othersNearby =>
      _('അടുത്തുള്ള മറ്റു വക്കീലന്മാർ', 'Other lawyers near you');
  String get showMore => _('കൂടുതൽ കാണിക്കൂ', 'Show more');
  String years(int n) => _('$n വർഷം പരിചയം', '$n ${n == 1 ? 'year' : 'years'}');
  String get listNote => _(
    'Lejit-ന്റെ പട്ടികയിൽ നിന്ന്. വിവരങ്ങൾ വക്കീലിനോട് ചോദിച്ച് ഉറപ്പാക്കൂ.',
    'From Lejit’s list. Check the details with the lawyer.',
  );
  String get nobody => _('ഇവിടെ ആരെയും കണ്ടില്ല', 'I found nobody here');
  String get nobodyMore => _(
    'മറ്റൊരു ജില്ല നോക്കൂ, അല്ലെങ്കിൽ 15100 വിളിക്കൂ.',
    'Try another district, or call 15100.',
  );
  String get otherPlace => _('മറ്റൊരു സ്ഥലം നോക്കാം', 'Try another place');
  String lawyerTrouble(LawyerTrouble t) => switch (t) {
    LawyerTrouble.offline => _(
      'ഇന്റർനെറ്റ് ഉണ്ടോ എന്ന് നോക്കൂ.',
      'Check your internet connection.',
    ),
    LawyerTrouble.service => _(
      'പട്ടിക ഇപ്പോൾ തുറക്കാൻ കഴിഞ്ഞില്ല.',
      'I couldn’t open the list just now.',
    ),
    LawyerTrouble.unknownPincode => _(
      'ഈ പിൻകോഡ് കണ്ടെത്തിയില്ല. ഒന്നുകൂടി നോക്കൂ.',
      'I couldn’t find this pincode. Please check it.',
    ),
  };

  static const _towns = {
    'thiruvananthapuram': 'തിരുവനന്തപുരം',
    'trivandrum': 'തിരുവനന്തപുരം',
    'kollam': 'കൊല്ലം',
    'pathanamthitta': 'പത്തനംതിട്ട',
    'alappuzha': 'ആലപ്പുഴ',
    'kottayam': 'കോട്ടയം',
    'idukki': 'ഇടുക്കി',
    'ernakulam': 'എറണാകുളം',
    'kochi': 'കൊച്ചി',
    'cochin': 'കൊച്ചി',
    'thrissur': 'തൃശ്ശൂർ',
    'palakkad': 'പാലക്കാട്',
    'malappuram': 'മലപ്പുറം',
    'kozhikode': 'കോഴിക്കോട്',
    'calicut': 'കോഴിക്കോട്',
    'wayanad': 'വയനാട്',
    'kannur': 'കണ്ണൂർ',
    'kasaragod': 'കാസർഗോഡ്',
  };

  /// A town or district. Stays in English when we don't know its Malayalam.
  String town(String name) =>
      ml ? _towns[name.trim().toLowerCase()] ?? name : name;
  String lookingIn(Place p) =>
      p.district == null ? p.pincode : town(p.district!);

  static const _areas = {
    'Civil lawyer': ('സിവിൽ കേസുകൾ', 'Civil'),
    'Family lawyer': ('കുടുംബ കേസുകൾ', 'Family'),
    'Criminal lawyer': ('ക്രിമിനൽ കേസുകൾ', 'Criminal'),
    'Corporate lawyer': ('കമ്പനി കാര്യങ്ങൾ', 'Company'),
    'Contract lawyer': ('കരാറുകൾ', 'Contracts'),
    'Bankruptcy lawyer': ('കടബാധ്യത', 'Bankruptcy'),
    'Cyber lawyer': ('സൈബർ കേസുകൾ', 'Cyber'),
    'Tax lawyer': ('നികുതി', 'Tax'),
    'Labour lawyer': ('തൊഴിൽ', 'Labour'),
  };

  /// What a lawyer takes, in plain words. "General Practice" says nothing
  /// useful, so it is left out.
  String areas(Lawyer lawyer) => [
    for (final area in lawyer.areas)
      if (_areas[area] case final (String, String) name) _(name.$1, name.$2),
  ].take(3).join(', ');

  // The other ways on
  String get writeNotice => _('നോട്ടീസ് എഴുതാം', 'Write a notice');
  String get writeNoticeMore => _('AI എഴുതിത്തരും', 'AI writes it for you');
  String get whatLaw => _('നിയമം എന്ത് പറയുന്നു?', 'What does the law say?');
  String get whatLawMore => _('ലളിതമായ മറുപടി', 'A plain answer');
  String get myCase => _('എന്റെ കേസ് നോക്കാം', 'Check my court case');
  String get myCaseMore => _('അടുത്ത തീയതി അറിയാം', 'See the next date');
  String get sample => _(
    'ഇതൊരു മാതൃകയാണ്. യഥാർത്ഥ സേവനം പിന്നീട് ചേർക്കും.',
    'This is a sample. The real service comes later.',
  );
  String helpTrouble(HelpTrouble t) => switch (t) {
    HelpTrouble.offline => _(
      'ഇന്റർനെറ്റ് ഉണ്ടോ എന്ന് നോക്കൂ.',
      'Check your internet connection.',
    ),
    HelpTrouble.service => _(
      'ഇപ്പോൾ കഴിഞ്ഞില്ല. വീണ്ടും ശ്രമിക്കൂ.',
      'That didn’t work just now. Try again.',
    ),
    HelpTrouble.wrongCode => _(
      'ഈ കോഡ് ശരിയല്ല. ഒന്നുകൂടി നോക്കൂ.',
      'That code isn’t right. Please check it.',
    ),
    HelpTrouble.signedOut => _(
      'ഒന്നുകൂടി നമ്പർ നൽകി കയറൂ.',
      'Please sign in with your number again.',
    ),
    HelpTrouble.otherAccount => _(
      'ഈ നമ്പർ Lejit-ൽ വക്കീലിന്റെയോ സ്ഥാപനത്തിന്റെയോ അക്കൗണ്ടാണ്. മറ്റൊരു നമ്പർ നൽകൂ.',
      'This number belongs to a lawyer or a company on Lejit. Use another number.',
    ),
    HelpTrouble.blocked => _(
      'ഈ നമ്പർ ഉപയോഗിച്ച് കയറാൻ കഴിയില്ല. Lejit-നെ ബന്ധപ്പെടൂ.',
      'This number can’t sign in. Please contact Lejit.',
    ),
    HelpTrouble.noSuchCase => _(
      'ഈ നമ്പറിൽ കേസ് കണ്ടില്ല. ഒന്നുകൂടി നോക്കൂ.',
      'I couldn’t find a case with this number. Please check it.',
    ),
  };

  // Signing in
  String get number => _('മൊബൈൽ നമ്പർ', 'Mobile number');
  String get numberWhy => _(
    'ഒരു കോഡ് SMS ആയി വരും. പാസ്‌വേഡ് വേണ്ട.',
    'We’ll text you a code. No password needed.',
  );
  String get numberHint => _('10 അക്ക നമ്പർ', '10-digit number');
  String get wrongNumber =>
      _('10 അക്ക മൊബൈൽ നമ്പർ എഴുതൂ.', 'Enter a 10-digit mobile number.');
  String get needName => _('രണ്ടും എഴുതൂ.', 'Fill in both.');
  String get goOn => _('മുന്നോട്ട്', 'Continue');
  String get sendCode => _('കോഡ് അയയ്ക്കൂ', 'Send the code');
  String get yourName => _('നിങ്ങളുടെ പേര്', 'Your name');
  String get nameWhy =>
      _('ആദ്യമായതുകൊണ്ട് മാത്രം ചോദിക്കുന്നു.', 'Asked only the first time.');
  String get firstName => _('പേര്', 'First name');
  String get lastName =>
      _('കുടുംബപ്പേര് അല്ലെങ്കിൽ ഇനിഷ്യൽ', 'Last name or initial');
  String get enterCode => _('കോഡ് നൽകൂ', 'Enter the code');
  String codeSentTo(String mobile) {
    final end = mobile.substring(mobile.length - 3);
    return _(
      '…$end എന്ന നമ്പറിലേക്ക് അയച്ചു.',
      'Sent to the number ending in $end.',
    );
  }

  String get codeLabel => _('6 അക്ക കോഡ്', '6-digit code');
  String get noCode => _('കോഡ് വന്നില്ലേ?', 'No code yet?');
  String get sendAgain => _('വീണ്ടും അയയ്ക്കാം', 'Send again');
  String sendAgainIn(int s) =>
      _('$s സെക്കൻഡിൽ വീണ്ടും അയയ്ക്കാം', 'Send again in ${s}s');
  String get changeNumber => _('നമ്പർ മാറ്റാം', 'Change number');
  String get noSms => _('മാതൃക: SMS അയയ്ക്കില്ല.', 'Sample: no SMS is sent.');
  String get anyCode =>
      _('മാതൃക: ഏത് 6 അക്കവും മതി.', 'Sample: any 6 digits will do.');

  // Asking a lawyer for a time
  String get askTime => _('സമയം ചോദിക്കാം', 'Ask for a time');
  String get whichDay => _('എന്ന്?', 'Which day?');
  String get whatTime => _('എപ്പോൾ?', 'What time?');
  String get tellLawyer => _('വക്കീലിനോട് പറയാനുള്ളത്', 'What to tell them');
  String get tellLawyerWhy => _(
    'നിങ്ങൾ പറഞ്ഞതാണ് ഇത്. മാറ്റാം.',
    'This is what you said. You can change it.',
  );
  String get aboutYou => _('നിങ്ങളെക്കുറിച്ച്', 'About you');
  String get age => _('വയസ്സ്', 'Age');
  String gender(Gender g) => switch (g) {
    Gender.woman => _('സ്ത്രീ', 'Woman'),
    Gender.man => _('പുരുഷൻ', 'Man'),
    Gender.other => _('മറ്റുള്ളവ', 'Other'),
  };
  String get today => _('ഇന്ന്', 'Today');
  String get tomorrow => _('നാളെ', 'Tomorrow');
  String get needDay => _('ഒരു ദിവസവും സമയവും തൊടൂ.', 'Pick a day and a time.');
  String get needAge => _(
    'വയസ്സ് എഴുതൂ, താഴെ ഒന്ന് തൊടൂ.',
    'Enter your age and pick one below it.',
  );
  String get needNote => _(
    'വക്കീലിനോട് എന്ത് പറയണം? ഒരു വരി എഴുതൂ.',
    'What should the lawyer know? Write a line.',
  );
  String get asked => _('ചോദിച്ചിട്ടുണ്ട്', 'Asked');
  String get askedMore => _(
    'വക്കീൽ സമ്മതിച്ചാൽ SMS വരും. അതുവരെ ഇത് ഉറപ്പായിട്ടില്ല.',
    'You’ll get an SMS when the lawyer agrees. It isn’t confirmed until then.',
  );
  String get fine => _('ശരി', 'OK');

  // The notice
  String get noticeReady => _('നോട്ടീസ് തയ്യാർ', 'Your notice is ready');
  String get noticeEdit => _(
    'വായിച്ചു നോക്കൂ. തൊട്ടാൽ മാറ്റാം.',
    'Read it through. Tap to change it.',
  );
  String get noticeCare => _(
    'അയയ്ക്കുന്നതിനു മുമ്പ് ഒരു വക്കീലിനെ കാണിക്കൂ.',
    'Show it to a lawyer before you send it.',
  );
  String get showLawyer => _('വക്കീലിനെ കാണിക്കാം', 'Show it to a lawyer');
  String get writingNotice => _('നോട്ടീസ് എഴുതുന്നു', 'Writing your notice');
  String get noticeTitle => _('നോട്ടീസ്', 'Notice');
  String get noticeFile => _('Nervazhi notice', 'Nervazhi notice');
  List<String> get noticeWork => [
    _('നിങ്ങൾ പറഞ്ഞത് വായിക്കുന്നു', 'Reading what you said'),
    _('എന്താണ് വേണ്ടതെന്ന് എഴുതുന്നു', 'Writing what you want'),
    _('മര്യാദയുള്ള ഭാഷയിലാക്കുന്നു', 'Making it polite and clear'),
  ];
  String noticeLetter({
    required String from,
    required DateTime on,
    required String story,
    required List<String> steps,
  }) => [
    _('തീയതി: ${day(on)} ${on.year}', 'Date: ${day(on)} ${on.year}'),
    _('അയയ്ക്കുന്നത്: $from', 'From: $from'),
    _('സ്വീകരിക്കുന്നത്: ____________', 'To: ____________'),
    '',
    story,
    '',
    _(
      'കോടതിയിൽ പോകാതെ ഇത് ഇങ്ങനെ തീർക്കണമെന്ന് അഭ്യർത്ഥിക്കുന്നു:',
      'I ask that we settle this without going to court, like this:',
    ),
    for (final (i, step) in steps.indexed) '${i + 1}. $step',
    '',
    _(
      'ഈ കത്ത് കിട്ടി 15 ദിവസത്തിനകം മറുപടി തരണം.',
      'Please reply within 15 days of getting this letter.',
    ),
    '',
    from,
  ].join('\n');

  // What the law says
  String get readingLaw => _('നിയമം നോക്കുന്നു', 'Looking at the law');
  List<String> get lawWork => [
    _('നിങ്ങൾ പറഞ്ഞത് വായിക്കുന്നു', 'Reading what you said'),
    _('ബന്ധപ്പെട്ട നിയമങ്ങൾ നോക്കുന്നു', 'Looking at the laws that apply'),
    _('ലളിതമായി എഴുതുന്നു', 'Putting it in plain words'),
  ];
  String get canDo => _('ഇനി ചെയ്യാവുന്നത്', 'What you can do now');
  String get laws => _('നോക്കിയ നിയമങ്ങൾ', 'Laws it looked at');
  String get judgments => _('സമാനമായ വിധികൾ', 'Similar judgments');

  // The court case
  String get myCaseTitle => _('എന്റെ കേസ്', 'My court case');
  String get cnrAsk => _(
    'കോടതി രേഖയിലെ CNR നമ്പർ എഴുതൂ.',
    'Enter the CNR number from your court papers.',
  );
  String get cnrLabel => _('CNR നമ്പർ', 'CNR number');
  String get cnrHelp => _(
    '16 അക്ഷരങ്ങളും അക്കങ്ങളും. ഇത് കോടതി രേഖകളുടെ മുകളിൽ കാണാം.',
    '16 letters and digits, near the top of your court papers.',
  );
  String get findingCase => _('കേസ് തിരയുന്നു…', 'Looking for your case…');
  String get otherCase => _('കേസ് മാറ്റാം', 'Change case');
  String get nextHearing => _('അടുത്ത ഹിയറിംഗ്', 'Next hearing');
  String get noHearing => _('തീയതി ആയിട്ടില്ല', 'No date yet');
  String get remindMe =>
      _('തലേന്ന് ഓർമ്മിപ്പിക്കാം', 'Remind me the day before');
  String get caseFar => _('കേസ് എവിടെ എത്തി?', 'How far it has come');
  String stage(CourtStage s) => switch (s) {
    CourtStage.filed => _('കേസ് ഫയൽ ചെയ്തു', 'Case filed'),
    CourtStage.noticeSent => _('നോട്ടീസ് അയച്ചു', 'Notice sent'),
    CourtStage.hearing => _('ഹിയറിംഗ്', 'Hearings'),
    CourtStage.decided => _('വിധി', 'Judgment'),
  };
  String get now => _('ഇപ്പോൾ ഇവിടെ', 'It is here now');
  String get orders => _('കോടതി ഉത്തരവുകൾ', 'Court orders');
  String inDays(int n) => switch (n) {
    0 => today,
    1 => tomorrow,
    _ => _('ഇനി $n ദിവസം', 'In $n days'),
  };

  // My things
  String get mine => _('എന്റെ കാര്യങ്ങൾ', 'My things');
  String get mineWhy => _(
    'നിങ്ങൾ ഉണ്ടാക്കിയതെല്ലാം ഇവിടെയുണ്ട്.',
    'Everything you’ve made is here.',
  );
  String get lastSettlement => _('അവസാനത്തെ പരിഹാരം', 'Last settlement');
  String get myNotice => _('എന്റെ നോട്ടീസ്', 'My notice');
  String get meeting => _('വക്കീലുമായുള്ള സമയം', 'Meeting with a lawyer');
  String visitState(VisitState s) => switch (s) {
    VisitState.pending => _('ഉറപ്പായിട്ടില്ല', 'Not confirmed yet'),
    VisitState.accepted => _('വക്കീൽ സമ്മതിച്ചു', 'The lawyer agreed'),
    VisitState.declined => _(
      'വക്കീലിന് ഈ സമയം പറ്റില്ല',
      'The lawyer can’t make this time',
    ),
    VisitState.cancelled => _('റദ്ദാക്കി', 'Cancelled'),
  };
  String get account => _('അക്കൗണ്ട്', 'Account');
  String get signIn => _('നമ്പർ ഉപയോഗിച്ച് കയറാം', 'Sign in with your number');
  String get signInWhy =>
      _('വക്കീലിനെ കാണാനും മറ്റും', 'For booking a lawyer and more');
  String get signOut => _('പുറത്തുകടക്കാം', 'Sign out');
  String get privacy =>
      _('എന്റെ വിവരങ്ങൾ എവിടെ പോകുന്നു?', 'Where does my information go?');
  String get privacyMore => _(
    'തർക്കം തീർക്കാൻ നിങ്ങൾ പറഞ്ഞത് Lejit AI-ക്ക് അയയ്ക്കും.\n'
        'നിങ്ങളുടെ ശബ്ദം എഴുത്താക്കുന്നത് ഫോണിലെ Google അല്ലെങ്കിൽ Apple ആണ്.\n'
        'വക്കീലിനെ തിരയുമ്പോൾ സ്ഥലം മാത്രം അയയ്ക്കും.\n'
        'കയറുമ്പോൾ നമ്പറും പേരും Lejit-ന് അയയ്ക്കും.\n'
        'സമയം ചോദിക്കുമ്പോൾ നിങ്ങൾ എഴുതിയതും നമ്പറും വയസ്സും വക്കീലിന് അയയ്ക്കും.\n'
        'ബാക്കിയെല്ലാം ഈ ഫോണിൽ മാത്രം.',
    'What you say about the dispute goes to Lejit AI.\n'
        'Google or Apple turns your voice into text.\n'
        'Looking for a lawyer sends only the place.\n'
        'Signing in sends your number and name to Lejit.\n'
        'Asking for a time sends the lawyer your note, number and age.\n'
        'Everything else stays on this phone.',
  );
  String get forgetAll =>
      _('ഫോണിലുള്ളതെല്ലാം മായ്ക്കാം', 'Delete everything on this phone');
  String get forgetAllAsk => _(
    'എല്ലാം മായ്ക്കണോ? തിരികെ കിട്ടില്ല.',
    'Delete everything? You can’t undo this.',
  );

  // Dates
  static const _months = [
    ('ജനുവരി', 'January'),
    ('ഫെബ്രുവരി', 'February'),
    ('മാർച്ച്', 'March'),
    ('ഏപ്രിൽ', 'April'),
    ('മേയ്', 'May'),
    ('ജൂൺ', 'June'),
    ('ജൂലൈ', 'July'),
    ('ഓഗസ്റ്റ്', 'August'),
    ('സെപ്റ്റംബർ', 'September'),
    ('ഒക്ടോബർ', 'October'),
    ('നവംബർ', 'November'),
    ('ഡിസംബർ', 'December'),
  ];
  static const _days = [
    ('തിങ്കൾ', 'Monday'),
    ('ചൊവ്വ', 'Tuesday'),
    ('ബുധൻ', 'Wednesday'),
    ('വ്യാഴം', 'Thursday'),
    ('വെള്ളി', 'Friday'),
    ('ശനി', 'Saturday'),
    ('ഞായർ', 'Sunday'),
  ];
  String month(DateTime d) =>
      _(_months[d.month - 1].$1, _months[d.month - 1].$2);

  /// "18 February"
  String day(DateTime d) => '${d.day} ${month(d)}';
  String weekday(DateTime d) =>
      _(_days[d.weekday - 1].$1, _days[d.weekday - 1].$2);
  String time(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final clock = '$hour:${'${d.minute}'.padLeft(2, '0')}';
    if (!ml) return '$clock ${d.hour < 12 ? 'am' : 'pm'}';
    final part = switch (d.hour) {
      < 12 => 'രാവിലെ',
      12 => 'ഉച്ചയ്ക്ക്',
      < 16 => 'ഉച്ചകഴിഞ്ഞ്',
      _ => 'വൈകിട്ട്',
    };
    return '$part $clock';
  }

  /// Kerala first. The names on the left are the ones the service expects.
  static const states = {
    'Kerala': 'കേരളം',
    'Andaman and Nicobar': 'ആൻഡമാൻ നിക്കോബാർ',
    'Andhra Pradesh': 'ആന്ധ്രാപ്രദേശ്',
    'Arunachal Pradesh': 'അരുണാചൽ പ്രദേശ്',
    'Assam': 'അസം',
    'Bihar': 'ബിഹാർ',
    'Chandigarh': 'ചണ്ഡീഗഢ്',
    'Chhattisgarh': 'ഛത്തീസ്ഗഢ്',
    'Dadra and Nagar Haveli': 'ദാദ്ര നഗർ ഹവേലി',
    'Daman and Diu': 'ദാമൻ ദിയു',
    'Delhi': 'ഡൽഹി',
    'Goa': 'ഗോവ',
    'Gujarat': 'ഗുജറാത്ത്',
    'Haryana': 'ഹരിയാന',
    'Himachal Pradesh': 'ഹിമാചൽ പ്രദേശ്',
    'Jammu and Kashmir': 'ജമ്മു കശ്മീർ',
    'Jharkhand': 'ഝാർഖണ്ഡ്',
    'Karnataka': 'കർണാടക',
    'Ladakh': 'ലഡാക്ക്',
    'Lakshadweep': 'ലക്ഷദ്വീപ്',
    'Madhya Pradesh': 'മധ്യപ്രദേശ്',
    'Maharashtra': 'മഹാരാഷ്ട്ര',
    'Manipur': 'മണിപ്പൂർ',
    'Meghalaya': 'മേഘാലയ',
    'Mizoram': 'മിസോറം',
    'Nagaland': 'നാഗാലാൻഡ്',
    'Odisha': 'ഒഡീഷ',
    'Puducherry': 'പുതുച്ചേരി',
    'Punjab': 'പഞ്ചാബ്',
    'Rajasthan': 'രാജസ്ഥാൻ',
    'Sikkim': 'സിക്കിം',
    'Tamil Nadu': 'തമിഴ്‌നാട്',
    'Telangana': 'തെലങ്കാന',
    'Tripura': 'ത്രിപുര',
    'Uttar Pradesh': 'ഉത്തർപ്രദേശ്',
    'Uttarakhand': 'ഉത്തരാഖണ്ഡ്',
    'West Bengal': 'പശ്ചിമ ബംഗാൾ',
  };
  String place(String state) => ml ? states[state]! : state;
}

/// ₹1,25,000, the way it is written in India.
String rupees(int amount) => '₹${grouped(amount)}';

/// 1,25,000
String grouped(int amount) {
  final digits = '$amount';
  if (digits.length <= 3) return digits;
  final head = digits.substring(0, digits.length - 3);
  final front = head.replaceAllMapped(
    RegExp(r'\B(?=(\d{2})+(?!\d))'),
    (_) => ',',
  );
  return '$front,${digits.substring(digits.length - 3)}';
}

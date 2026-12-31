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
String rupees(int amount) {
  final digits = '$amount';
  if (digits.length <= 3) return '₹$digits';
  final head = digits.substring(0, digits.length - 3);
  final grouped = head.replaceAllMapped(
    RegExp(r'\B(?=(\d{2})+(?!\d))'),
    (_) => ',',
  );
  return '₹$grouped,${digits.substring(digits.length - 3)}';
}

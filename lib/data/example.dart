import 'mediator.dart';

/// The built-in example. It never goes to the AI, so people can see what they
/// will get before they share anything of their own.
abstract final class Example {
  static String story({required bool ml}) => ml
      ? 'രാഹുലിന്റെ വാടക ഫ്ലാറ്റ് ഒഴിഞ്ഞു. ₹60,000 ഡിപ്പോസിറ്റ് തിരികെ തന്നില്ല. പെയിന്റിങ്ങിന് ₹12,000 ആയെന്ന് പറയുന്നു.'
      : 'I left Rahul’s rented flat. He hasn’t returned my ₹60,000 deposit. He says painting cost ₹12,000.';

  static bool isStory(String text) =>
      text.trim() == story(ml: true) || text.trim() == story(ml: false);

  static Suggestion answer({required bool ml}) => ml
      ? const Suggestion(
          isExample: true,
          money: (sure: 48000, open: 12000),
          steps: [
            '₹48,000 രാഹുൽ രണ്ടാഴ്ചയ്ക്കകം തിരികെ തരുന്നു.',
            'രാഹുൽ ₹12,000-ന്റെ ബിൽ കാണിക്കുന്നു. ബില്ലില്ലെങ്കിൽ അതും തരുന്നു.',
            'സമ്മതിച്ചത് രണ്ടുപേരും എഴുതി ഒപ്പിടുന്നു.',
          ],
          summary:
              'നിങ്ങൾ രാഹുലിന്റെ ഫ്ലാറ്റ് ഒഴിഞ്ഞു. ₹60,000 ഡിപ്പോസിറ്റ് തിരികെ കിട്ടിയിട്ടില്ല. പെയിന്റിങ്ങിന് ₹12,000 ആയെന്ന് രാഹുൽ പറയുന്നു.',
          needs:
              'നിങ്ങൾക്ക് ഡിപ്പോസിറ്റ് വേഗം കിട്ടണം. പെയിന്റിങ് ചെലവ് നഷ്ടമാകരുതെന്നാണ് രാഹുലിന്.\n'
              '₹12,000-നെക്കുറിച്ചു മാത്രമാണ് തർക്കം. അതുകൊണ്ട് ബാക്കി തുക വൈകിക്കേണ്ടതില്ല.',
          care:
              'വാടക കരാറിൽ പെയിന്റിങ്ങിനെക്കുറിച്ച് എന്താണ് പറയുന്നതെന്ന് നോക്കൂ.',
        )
      : const Suggestion(
          malayalam: false,
          isExample: true,
          money: (sure: 48000, open: 12000),
          steps: [
            'Rahul returns ₹48,000 within two weeks.',
            'Rahul shows the ₹12,000 painting bill. With no bill, he returns that too.',
            'You both write it down and sign.',
          ],
          summary:
              'You left Rahul’s flat and haven’t got your ₹60,000 deposit back. Rahul says painting cost ₹12,000.',
          needs:
              'You want the deposit back soon. Rahul doesn’t want to lose the painting cost.\n'
              'Only the ₹12,000 is in dispute, so the rest needn’t wait.',
          care: 'Check what the rent agreement says about painting.',
        );
}

# Nervazhi · നേർവഴി

(Called Samadhanam until 31 December 2026. The app ID is `com.lejit.nervazhi`.
Only the Dart package name still uses the old name.)

Tell an AI about a dispute and get a fair way to settle it. There is no human
mediator. Malayalam first, with English one tap away.

## Three steps, one place

There are no pages to get lost in. Everything happens on one pool of water
(`widgets/water.dart`), and `screens/home_screen.dart` moves between the steps.

1. **Tell it** (`tell_view.dart`): speak or type, pick the kind of dispute, tap
   one button. Kerala is already chosen. While the person speaks, the water
   moves with their voice (`listening_view.dart`).
2. **AI works on it** (`working_view.dart`): the two sides' ripples come closer
   at each stage, and it moves on by itself.
3. **The settlement** (`settlement_view.dart`): the steps first, the reasons
   one tap away. Send it, or take it as a Word file.

If the other person says no, **"അവർ സമ്മതിച്ചില്ലെങ്കിൽ?"** under the steps
leads on: find a lawyer and ask for a time, write a notice, see what the law
says, follow a court case, or ring free legal aid on 15100. "My things" (the
person icon on the first page) holds what they have made.

`screens/home_screen.dart` keeps the pages under the open one, so back always
goes where the person came from. A mobile number is asked for only when
something needs it (`sign_in_view.dart`), and leads straight back there.

## Run it

```
flutter pub get
flutter run
flutter test
```

## The AI

`data/lejit_mediator.dart` calls Lejit's own mediation service, the one behind
Case Mediation on the web: `POST https://ai.lejit.ai/api/v2/mediate`.
To use another address: `flutter run --dart-define=LEJIT_AI=https://…/api/v2`.

The **Example** on the first screen is built in and never goes to the AI.

**Malayalam answers.** `/mediate` has no language setting, so the app asks for
simple Malayalam at the end of the text (`malayalamNote`). The live service
answered in Malayalam this way on 27 December 2026. If it ever answers in
English, the app shows the answer and says so.

The service needs at least 50 characters. Shorter text and random letters are
stopped on the phone (`data/clarity.dart`), and the app asks a question instead.

## The lawyers

`data/lejit_lawyers.dart` reads Lejit's public list, the one its website shows
to guests: `GET https://api.lejit.ai/v2/backend/api/law-firm/get-all-law-firms`.
It only reads. It sends a pincode and the kind of lawyer, never the dispute. To
use another address: `--dart-define=LEJIT_API=https://…/v2/backend/api`.

The app keeps the name, town, practice areas and years, and drops the rest of
the answer. Most lawyers were imported without practice areas or experience, so
those who say they take this kind of dispute come first, and nothing is made up
for the others. Lejit's `verified` flag only means that an email or phone was
confirmed, so the app doesn't show it. Booking comes with number OTP.

## Samples, and Lejit's test server

The screens talk to `data/help.dart`. Behind it is one of these:

- `flutter run`: made-up answers (`sample_help.dart`). Nothing leaves the
  phone, and the screens say it is a sample. Any six digits work as the code,
  except 000000. A case number ending in 0000 is not found.
- `flutter run --dart-define=SERVER=dev`: real login on `dev.api.lejit.ai`
  (`lejit_help.dart`). Notices, legal opinions and court cases are still samples.
- Add `--dart-define=TEST_LAWYER=<account id>` to book for real. A booking on
  the test server emails and texts the lawyer, so only this one lawyer gets
  requests. The id is `createdBy._id` in the lawyer list of the test server.
- Add `--dart-define=REFERRAL=<code>` to mark people who joined through this app.

`LejitHelp` refuses the live server on purpose. A release build hides all of
this unless `SERVER` or `SAMPLES=true` is given.

The sign-in is kept in the phone's Keychain or Keystore and lasts 7 days. After
that the app asks for the number again and goes on with what it was doing. The
reminder switch on a court case is remembered but doesn't ring yet.

**Never call `/auth/signup/send-otp` for a number that `/auth/login/send-otp`
says is not a citizen's.** It would turn a lawyer's unfinished account into a
citizen's.

## What leaves the phone

- The dispute goes to the Lejit AI service when the main button is tapped.
- Speech goes to the phone's own speech recognition (Google or Apple).
- A pincode and the kind of lawyer go to Lejit when someone looks for a lawyer.
- Signing in sends the number and name to Lejit. Booking sends the note, name,
  number, age and gender to Lejit, which tells the lawyer.
- What the person has made is kept on the phone, and can be deleted.
- The screen is hidden in the list of recent apps, on Android and iPhone.

## Rules to keep

- **Colour has meaning.** Blue is the person holding the phone, amber is the
  other person, green is what they share. All colours are in `theme.dart`.
- **The water is the only decoration.** It always shows something real: who is
  speaking, how close the two sides are. It stays still for people who ask their
  phone for less motion.
- **No courtrooms.** No gavels, scales or columns.
- **Say who, not "Party 1".** Answers are reworded to "the tenant".
- **Every word on screen is in `words.dart`**, Malayalam beside English.

Fonts: Anek Latin and Anek Malayalam by Ek Type, SIL Open Font License
(`assets/fonts/OFL.txt`).

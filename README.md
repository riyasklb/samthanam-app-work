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

## What leaves the phone

- The dispute goes to the Lejit AI service when the main button is tapped.
- Speech goes to the phone's own speech recognition (Google or Apple).
- Only the latest suggestion is kept, on the phone. It can be deleted.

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

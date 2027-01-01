import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'app_model.dart';
import 'data/lejit_help.dart';
import 'data/lejit_lawyers.dart';
import 'data/lejit_mediator.dart';
import 'data/listener.dart';
import 'data/sample_help.dart';
import 'data/vault.dart';

/// Login, booking, notices, legal opinions and court cases still run on samples.
/// They show while developing, and stay out of a release build unless asked for
/// with `--dart-define=SAMPLES=true`.
const _samples = bool.fromEnvironment('SAMPLES', defaultValue: !kReleaseMode);

/// `--dart-define=SERVER=dev` signs in and books on Lejit's test server.
const _server = String.fromEnvironment('SERVER');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final model = await AppModel.load(
    mediator: LejitMediator(),
    listener: PhoneListener(),
    // The two servers have different lawyers, so the list and the booking must
    // come from the same one.
    lawyers: _server == 'dev'
        ? LejitLawyers(server: devServer)
        : LejitLawyers(),
    help: switch (_server) {
      'dev' => LejitHelp(
        server: devServer,
        vault: PhoneVault(),
        others: SampleHelp(),
      ),
      '' => _samples ? SampleHelp() : null,
      _ => throw UnsupportedError('Only SERVER=dev is connected.'),
    },
  );
  runApp(NervazhiApp(model: model));
}

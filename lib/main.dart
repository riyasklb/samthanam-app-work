import 'package:flutter/material.dart';

import 'app.dart';
import 'app_model.dart';
import 'data/lejit_mediator.dart';
import 'data/listener.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final model = await AppModel.load(
    mediator: LejitMediator(),
    listener: PhoneListener(),
  );
  runApp(SamadhanamApp(model: model));
}

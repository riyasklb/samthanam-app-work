import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_model.dart';
import 'screens/home_screen.dart';
import 'theme.dart';
import 'widgets/privacy_cover.dart';

class NervazhiApp extends StatelessWidget {
  const NervazhiApp({super.key, required this.model});

  final AppModel model;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => MaterialApp(
      title: 'Nervazhi',
      debugShowCheckedModeBanner: false,
      locale: Locale(model.words.code, 'IN'),
      supportedLocales: const [Locale('ml', 'IN'), Locale('en', 'IN')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: appTheme(malayalam: model.words.ml),
      builder: (context, child) =>
          PrivacyCover(name: model.words.appName, child: child!),
      home: HomeScreen(model: model),
    ),
  );
}

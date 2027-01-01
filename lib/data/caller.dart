import 'package:url_launcher/url_launcher.dart';

/// India's free legal aid line, run by the National Legal Services Authority.
const legalAid = '15100';

/// Opens the phone with the number filled in. False when it couldn't.
Future<bool> callLegalAid() async {
  try {
    return await launchUrl(Uri(scheme: 'tel', path: legalAid));
  } catch (_) {
    return false;
  }
}

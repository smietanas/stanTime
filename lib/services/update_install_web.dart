import 'package:url_launcher/url_launcher.dart';

Future<void> installApk(String url, String version) async {
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

Future<void> installApk(String url, String version) async {
  final response = await http
      .get(Uri.parse(url))
      .timeout(const Duration(seconds: 120));
  if (response.statusCode != 200) {
    throw Exception('Nie udało się pobrać pliku APK');
  }
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/stanTime-$version.apk');
  await file.writeAsBytes(response.bodyBytes);
  final result = await OpenFilex.open(
    file.path,
    type: 'application/vnd.android.package-archive',
  );
  if (result.type != ResultType.done) {
    throw Exception(result.message);
  }
}

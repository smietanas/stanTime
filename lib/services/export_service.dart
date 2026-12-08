import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ExportService {
  static Future<void> sendByEmail(String json) async {
    final uri = Uri(
      scheme: 'mailto',
      queryParameters: <String, String>{
        'subject': 'stanTime - kopia zapasowa',
        'body': json,
      },
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      throw Exception('Nie udało się otworzyć klienta poczty');
    }
  }

  static Future<void> share(String json) async {
    await SharePlus.instance.share(
      ShareParams(text: json, subject: 'stanTime - kopia zapasowa'),
    );
  }

  static Future<String?> pickBackupFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json', 'txt'],
    );
    if (result.isEmpty) return null;
    final bytes = await result.first.readAsBytes();
    return utf8.decode(bytes, allowMalformed: true);
  }
}

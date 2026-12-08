import 'dart:convert';

import 'package:http/http.dart' as http;

import 'update_install_io.dart' if (dart.library.html) 'update_install_web.dart';

class UpdateInfo {
  final String version;
  final int buildNumber;
  final String apkUrl;
  final String notes;

  const UpdateInfo({
    required this.version,
    required this.buildNumber,
    required this.apkUrl,
    required this.notes,
  });

  String get label => '$version ($buildNumber)';
}

class UpdateService {
  static const String manifestUrl =
      'https://smietanas.github.io/stanTime/update.json';

  static Future<UpdateInfo?> fetchLatest() async {
    try {
      final response = await http
          .get(Uri.parse(manifestUrl))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      final version = decoded['version']?.toString() ?? '';
      final buildNumber = decoded['buildNumber'] is int
          ? decoded['buildNumber'] as int
          : int.tryParse(decoded['buildNumber']?.toString() ?? '') ?? 0;
      final apkUrl = decoded['apkUrl']?.toString() ?? '';
      final notes = decoded['notes']?.toString() ?? '';
      if (version.isEmpty || apkUrl.isEmpty) return null;
      return UpdateInfo(
        version: version,
        buildNumber: buildNumber,
        apkUrl: apkUrl,
        notes: notes,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> install(UpdateInfo info) =>
      installApk(info.apkUrl, info.version);

  static bool isNewer(
    UpdateInfo latest,
    String currentVersion,
    int currentBuildNumber,
  ) {
    return _isNewer(
      latest.version,
      latest.buildNumber,
      currentVersion,
      currentBuildNumber,
    );
  }

  static bool _isNewer(
    String remoteVersion,
    int remoteBuild,
    String localVersion,
    int localBuild,
  ) {
    final remote = _parts(remoteVersion);
    final local = _parts(localVersion);
    for (var i = 0; i < 3; i++) {
      if (remote[i] > local[i]) return true;
      if (remote[i] < local[i]) return false;
    }
    return remoteBuild > localBuild;
  }

  static List<int> _parts(String version) {
    final cleaned = version.split('+').first;
    final parts = cleaned
        .split('.')
        .map((part) => int.tryParse(part) ?? 0)
        .toList(growable: true);
    while (parts.length < 3) {
      parts.add(0);
    }
    return parts.take(3).toList(growable: false);
  }
}

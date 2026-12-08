import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../navigation.dart';
import '../services/update_service.dart';

class UpdateGate extends StatefulWidget {
  const UpdateGate({super.key, required this.child});

  static final ValueNotifier<int> checkRequested = ValueNotifier<int>(0);
  static bool _showResultOnNextCheck = false;

  static void requestCheck({bool showResult = false}) {
    _showResultOnNextCheck = showResult;
    checkRequested.value++;
  }

  final Widget child;

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  bool _checked = false;
  bool _busy = false;
  bool _showResult = false;

  @override
  void initState() {
    super.initState();
    UpdateGate.checkRequested.addListener(_onRequested);
  }

  void _onRequested() {
    _checked = false;
    _showResult = UpdateGate._showResultOnNextCheck;
    UpdateGate._showResultOnNextCheck = false;
    unawaited(_check());
  }

  @override
  void dispose() {
    UpdateGate.checkRequested.removeListener(_onRequested);
    super.dispose();
  }

  BuildContext? get _dialogContext => appNavigatorKey.currentContext;

  void _message(String text) {
    final context = _dialogContext;
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> _check() async {
    if (_checked || !kReleaseMode) return;
    final context = _dialogContext;
    if (context == null) return;
    _checked = true;

    final info = await checkForUpdate();
    if (!context.mounted) return;
    if (info == null) {
      if (_showResult) {
        _message('Nie znaleziono nowszej wersji lub brak połączenia');
      }
      return;
    }

    bool? update;
    try {
      update = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Dostępna aktualizacja'),
          content: Text(
            'Nowa wersja ${info.version} jest gotowa. '
            'Zaktualizuj aplikację, aby być zawsze na bieżąco.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Później'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Aktualizuj'),
            ),
          ],
        ),
      );
    } catch (_) {
      if (_showResult) _message('Nie udało się pokazać dialogu aktualizacji');
      return;
    }

    if (update == true) {
      await _download(info.url);
    }
  }

  Future<void> _download(String url) async {
    if (mounted) setState(() => _busy = true);
    try {
      await downloadAndInstall(url);
    } catch (error) {
      _message('Nie udało się pobrać aktualizacji: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_busy)
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x55000000),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}

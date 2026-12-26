import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import '../ui/app_icons.dart';
import 'updater.dart';

enum UpdateStatus { idle, checking, upToDate, downloading, ready, error }

/// Stato dell'aggiornamento, condiviso tra avvio, banner nella home e impostazioni.
class UpdateState extends ChangeNotifier {
  UpdateStatus status = UpdateStatus.idle;
  UpdateInfo? info;
  File? file;
  double progress = 0;
  String? error;
  String version = '';

  Future<void> loadVersion() async {
    version = await Updater.currentVersion();
    notifyListeners();
  }

  /// Controlla e, se c'è una versione nuova, la scarica subito. `auto` = all'avvio (silenzioso).
  Future<void> checkAndDownload({bool auto = false}) async {
    if (status == UpdateStatus.checking || status == UpdateStatus.downloading) return;
    if (auto && (await db.watchSetting('autoUpdate').first) == 'false') return;
    status = UpdateStatus.checking;
    error = null;
    notifyListeners();
    final found = await Updater.check();
    if (found == null) {
      status = UpdateStatus.upToDate;
      info = null;
      notifyListeners();
      return;
    }
    info = found;
    status = UpdateStatus.downloading;
    progress = 0;
    notifyListeners();
    try {
      file = await Updater.download(found, onProgress: (v) {
        progress = v;
        notifyListeners();
      });
      status = UpdateStatus.ready;
    } catch (e) {
      status = UpdateStatus.error;
      error = 'Download non riuscito. Riprova più tardi.';
    }
    notifyListeners();
  }

  Future<void> install(BuildContext context) async {
    final f = file;
    if (f == null) return;
    await Updater.install(f);
    if (Platform.isLinux && context.mounted) {
      final cmd = Updater.linuxCommand(f);
      showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Installa l\'aggiornamento'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Il file è stato aperto con l\'installazione di sistema. Se non parte, dal terminale:'),
            const SizedBox(height: 10),
            SelectableText(cmd, style: const TextStyle(fontFamily: 'monospace')),
            const SizedBox(height: 10),
            const Text('Poi chiudi BudgetRun (Esci dall\'icona vicino all\'orologio) e riaprilo.'),
          ]),
          actions: [
            TextButton(
                onPressed: () => Clipboard.setData(ClipboardData(text: cmd)),
                child: const Text('Copia comando')),
            FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Chiudi')),
          ],
        ),
      );
    }
  }
}

final updates = UpdateState();

/// Striscia in cima alla home quando c'è un aggiornamento scaricato.
class UpdateBanner extends StatelessWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: updates,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        if (updates.status == UpdateStatus.downloading && updates.info != null) {
          return _bar(scheme, ic(Icons.download), 'Scarico la versione ${updates.info!.version}… ${(updates.progress * 100).round()}%', null);
        }
        if (updates.status == UpdateStatus.ready && updates.info != null) {
          return _bar(scheme, ic(Icons.system_update), 'Aggiornamento ${updates.info!.version} pronto', FilledButton.tonal(
            onPressed: () => updates.install(context),
            child: const Text('Installa'),
          ));
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _bar(ColorScheme scheme, IconData icon, String text, Widget? action) => Material(
        color: scheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            Icon(icon, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: TextStyle(color: scheme.onSecondaryContainer))),
            if (action != null) action,
          ]),
        ),
      );
}

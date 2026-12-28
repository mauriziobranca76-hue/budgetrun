import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _repo = 'mauriziobranca76-hue/budgetrun';

/// Una versione più recente trovata su GitHub.
class UpdateInfo {
  UpdateInfo({
    required this.version,
    required this.assetName,
    required this.url,
    required this.size,
    required this.notes,
  });
  final String version;
  final String assetName;
  final String url;
  final int size;
  final String notes;
}

/// Confronta due versioni "1.2.0" / "v1.10.3": positivo se a è più recente di b.
int compareVersions(String a, String b) {
  List<int> parse(String v) => v
      .replaceFirst(RegExp(r'^[vV]'), '')
      .split('+')
      .first
      .split('.')
      .map((e) => int.tryParse(e) ?? 0)
      .toList();
  final x = parse(a), y = parse(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}

/// Dal JSON di una release GitHub sceglie il file giusto per questo sistema (.apk su Android, .deb su Linux).
UpdateInfo? parseRelease(
  Map<String, dynamic> json, {
  required String current,
  required String ext,
}) {
  final tag = (json['tag_name'] as String?) ?? '';
  if (tag.isEmpty || json['draft'] == true || json['prerelease'] == true)
    return null;
  if (compareVersions(tag, current) <= 0) return null;
  for (final a in (json['assets'] as List? ?? const [])) {
    final name = (a['name'] as String?) ?? '';
    if (name.endsWith(ext)) {
      return UpdateInfo(
        version: tag.replaceFirst(RegExp(r'^[vV]'), ''),
        assetName: name,
        url: a['browser_download_url'] as String,
        size: (a['size'] as num?)?.toInt() ?? 0,
        notes: (json['body'] as String?) ?? '',
      );
    }
  }
  return null;
}

class Updater {
  /// Versione installata, es. "1.2.0".
  static Future<String> currentVersion() async =>
      (await PackageInfo.fromPlatform()).version;

  static String? get _ext =>
      Platform.isAndroid ? '.apk' : (Platform.isLinux ? '.deb' : null);

  /// Cerca una versione più recente. Restituisce null se sei aggiornato o non c'è rete.
  static Future<UpdateInfo?> check() async {
    final ext = _ext;
    if (ext == null) return null;
    try {
      final r = await http
          .get(
            Uri.parse('https://api.github.com/repos/$_repo/releases/latest'),
            headers: {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) return null;
      return parseRelease(
        jsonDecode(r.body) as Map<String, dynamic>,
        current: await currentVersion(),
        ext: ext,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<Directory> _dir() async {
    final base = await getApplicationCacheDirectory();
    final d = Directory(p.join(base.path, 'aggiornamenti'));
    await d.create(recursive: true);
    return d;
  }

  /// Scarica il file della nuova versione (se già scaricato intero lo riusa). Toglie i vecchi.
  static Future<File> download(
    UpdateInfo info, {
    void Function(double)? onProgress,
  }) async {
    final dir = await _dir();
    for (final f in dir.listSync().whereType<File>()) {
      if (p.basename(f.path) != info.assetName) {
        try {
          f.deleteSync();
        } catch (_) {}
      }
    }
    final file = File(p.join(dir.path, info.assetName));
    if (file.existsSync() && info.size > 0 && file.lengthSync() == info.size)
      return file;
    final client = http.Client();
    try {
      final res = await client.send(http.Request('GET', Uri.parse(info.url)));
      if (res.statusCode != 200)
        throw Exception('Download non riuscito (${res.statusCode})');
      final tmp = File('${file.path}.part');
      final sink = tmp.openWrite();
      var got = 0;
      final total = res.contentLength ?? info.size;
      await for (final chunk in res.stream) {
        sink.add(chunk);
        got += chunk.length;
        if (total > 0) onProgress?.call(got / total);
      }
      await sink.close();
      await tmp.rename(file.path);
      return file;
    } finally {
      client.close();
    }
  }

  /// Android: apre l'installazione guidata del sistema (conferma sul telefono).
  static Future<void> installAndroid(File file) async {
    await OpenFilex.open(
      file.path,
      type: 'application/vnd.android.package-archive',
    );
  }

  /// Linux: installa il .deb con la richiesta di password grafica del sistema (polkit).
  /// Restituisce null se è andata bene, altrimenti il motivo.
  static Future<String?> installLinux(File file) async {
    try {
      final r = await Process.run('pkexec', [
        'env',
        'DEBIAN_FRONTEND=noninteractive',
        'apt-get',
        'install',
        '-y',
        '--allow-downgrades',
        file.path,
      ]);
      if (r.exitCode == 0) return null;
      if (r.exitCode == 126 || r.exitCode == 127)
        return 'Installazione annullata (password non confermata).';
      final err = '${r.stderr}'.trim();
      return err.isEmpty
          ? 'Installazione non riuscita (codice ${r.exitCode}).'
          : err.split('\n').last;
    } catch (_) {
      return 'Non riesco ad avviare l\'installazione di sistema.';
    }
  }

  /// Riapre BudgetRun dopo l'aggiornamento: parte tra un attimo, quando questa copia si è chiusa.
  static Future<void> relaunchLinux() async {
    final exe = File('/usr/bin/budgetrun').existsSync()
        ? '/usr/bin/budgetrun'
        : Platform.resolvedExecutable;
    await Process.start('sh', [
      '-c',
      'sleep 2; exec "\$0"',
      exe,
    ], mode: ProcessStartMode.detached);
  }

  /// Comando da dare a mano su Linux se l'apertura automatica non installa.
  static String linuxCommand(File file) => 'sudo apt install ${file.path}';
}

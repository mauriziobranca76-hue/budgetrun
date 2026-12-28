import 'dart:io';

/// Avvio automatico all'accesso (solo Linux): un file in `~/.config/autostart`.
/// L'app parte ridotta a icona nell'area di notifica (`--minimized`).
/// Su Android non esiste e non serve.
class Autostart {
  Autostart({String? configDir, String? executable})
    : _dir = configDir ?? _defaultConfigDir(),
      _exe = executable ?? _defaultExecutable();

  static bool get supported => Platform.isLinux;

  final String _dir;
  final String _exe;

  static String _defaultConfigDir() =>
      Platform.environment['XDG_CONFIG_HOME'] ??
      '${Platform.environment['HOME']}/.config';

  /// Se installata col pacchetto, usa il comando di sistema; altrimenti questo eseguibile.
  static String _defaultExecutable() => File('/usr/bin/budgetrun').existsSync()
      ? '/usr/bin/budgetrun'
      : Platform.resolvedExecutable;

  File get _file => File('$_dir/autostart/it.branca.budgetrun.desktop');

  bool get enabled => _file.existsSync();

  String get _content =>
      '''[Desktop Entry]
Type=Application
Name=BudgetRun
Comment=Spese mensili e sincronizzazione con Google Drive
Exec=$_exe --minimized
Icon=budgetrun
Terminal=false
X-GNOME-Autostart-enabled=true
''';

  Future<void> set(bool on) async {
    if (!on) {
      if (_file.existsSync()) await _file.delete();
      return;
    }
    await _file.parent.create(recursive: true);
    await _file.writeAsString(_content);
  }

  /// Se l'avvio automatico è attivo ma il file è di una versione vecchia (senza
  /// `--minimized`, o con un percorso cambiato), lo riscrive: così l'app parte ridotta a icona.
  Future<void> repair() async {
    if (!enabled) return;
    if (_file.readAsStringSync() != _content)
      await _file.writeAsString(_content);
  }
}

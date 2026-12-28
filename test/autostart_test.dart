import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/ui/autostart.dart';

void main() {
  test('abilita e disabilita l\'avvio automatico', () async {
    final tmp = Directory.systemTemp.createTempSync('br-autostart');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final a = Autostart(configDir: tmp.path, executable: '/usr/bin/budgetrun');
    expect(a.enabled, isFalse);
    await a.set(true);
    expect(a.enabled, isTrue);
    final txt = File('${tmp.path}/autostart/it.branca.budgetrun.desktop')
        .readAsStringSync();
    expect(txt, contains('Exec=/usr/bin/budgetrun --minimized'));
    expect(txt, contains('Icon=budgetrun'));
    await a.set(false);
    expect(a.enabled, isFalse);
  });

  test('ripara un file di avvio vecchio senza --minimized', () async {
    final tmp = Directory.systemTemp.createTempSync('br-autostart');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final f = File('${tmp.path}/autostart/it.branca.budgetrun.desktop')
      ..createSync(recursive: true)
      ..writeAsStringSync('[Desktop Entry]\nExec=/usr/bin/budgetrun\n');
    await Autostart(
      configDir: tmp.path,
      executable: '/usr/bin/budgetrun',
    ).repair();
    expect(
      f.readAsStringSync(),
      contains('Exec=/usr/bin/budgetrun --minimized'),
    );
  });
}

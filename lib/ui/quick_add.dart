import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/period.dart';
import '../core/summary.dart';
import '../data/database.dart';
import '../main.dart';
import 'tx_form.dart';

final navigatorKey = GlobalKey<NavigatorState>();

const _channel = MethodChannel('budgetrun/quick');

/// Inserimento al volo dal widget della schermata Home di Android: il widget apre
/// direttamente il modulo del nuovo movimento e, a salvataggio fatto (o annullando),
/// riporta alla schermata di prima senza lasciare l'app in primo piano.
class QuickAdd {
  static Future<void> start() async {
    if (!Platform.isAndroid) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'add') await _open(call.arguments as String?);
    });
    final pending = await _channel.invokeMethod<String>('pending');
    if (pending != null) await _open(pending);
  }

  static Future<void> _open(String? kind) async {
    // Aspetta che l'interfaccia sia pronta (avvio a freddo).
    for (var i = 0; i < 50 && navigatorKey.currentState == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    final startDay = await db.watchStartDay().first;
    final txKind = kind == 'income' ? TxKind.income : TxKind.expense;
    await nav.push(
      MaterialPageRoute(
        builder: (_) => TxForm(
          startDay: startDay,
          defaultPeriod: Period.forDate(DateTime.now(), startDay: startDay),
          initialKind: txKind,
        ),
      ),
    );
    await _channel.invokeMethod('back');
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/database.dart';
import '../data/recurring.dart';
import 'codec.dart';
import 'db_snapshot.dart';
import 'drive_auth.dart';
import 'drive_store.dart';
import 'snapshot.dart';

/// Sincronizza il database locale con il file su Google Drive.
///
/// Automatica: all'avvio, 8 secondi dopo ogni modifica e poi ogni 5 minuti.
/// Manuale: [syncNow]. Ogni sincronizzazione scarica, unisce riga per riga
/// (vince la modifica più recente) e ricarica solo se serve: due dispositivi
/// non si sovrascrivono a vicenda.
class SyncService extends ChangeNotifier {
  SyncService(this._db, this.auth) : _store = DriveStore(auth);

  final AppDatabase _db;
  final DriveAuth auth;
  final DriveStore _store;

  bool syncing = false;
  DateTime? lastSync;
  String? error;

  StreamSubscription<void>? _changes;
  Timer? _debounce, _periodic;
  bool _again = false;

  // Stato dell'ultima sincronizzazione riuscita: permette di non scaricare il file
  // da Drive se non è cambiato (risparmia dati sul telefono).
  String? _knownVersion;
  Snapshot? _cache;
  bool _dirty = true; // modifiche locali non ancora controllate

  bool get signedIn => auth.signedIn;

  Future<void> start() async {
    await auth.restore();
    notifyListeners();
    _changes = _db.anyChange.listen((_) {
      _dirty = true;
      if (syncing || !auth.signedIn) return;
      _debounce?.cancel();
      _debounce = Timer(const Duration(seconds: 8), syncNow);
    });
    _periodic = Timer.periodic(const Duration(minutes: 5), (_) => syncNow());
    if (auth.signedIn) unawaited(syncNow());
  }

  Future<void> signIn() async {
    error = null;
    notifyListeners();
    try {
      await auth.signIn();
      notifyListeners();
      await syncNow();
    } catch (e) {
      error = 'Accesso non riuscito: ${_msg(e)}';
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await auth.signOut();
    _knownVersion = null;
    _cache = null;
    lastSync = null;
    error = null;
    notifyListeners();
  }

  /// Sincronizzazione manuale o automatica. Se ne è già in corso una, ne accoda
  /// un'altra al termine.
  Future<void> syncNow() async {
    if (!auth.signedIn) return;
    if (syncing) {
      _again = true;
      return;
    }
    syncing = true;
    error = null;
    notifyListeners();
    try {
      do {
        _again = false;
        await _syncOnce();
      } while (_again);
      lastSync = DateTime.now();
    } catch (e) {
      error = _msg(e);
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  Future<void> _syncOnce() async {
    final version = await _store.remoteVersion(); // richiesta minuscola
    // Niente è cambiato né su Drive né qui: non c'è nulla da fare.
    if (version != null &&
        version == _knownVersion &&
        _cache != null &&
        !_dirty)
      return;
    _dirty = false; // le modifiche arrivate da ora in poi riaccendono il flag

    Snapshot? remote;
    if (version != null) {
      if (version == _knownVersion && _cache != null) {
        remote = _cache; // il file su Drive è quello che abbiamo già: niente download
      } else {
        final bytes = await _store.download();
        if (bytes != null) remote = decodeSnapshot(bytes);
      }
    }

    final local = await _db.exportSnapshot();
    final result = mergeSnapshots(local, remote);
    if (result.changedLocal) await _db.applySnapshot(result.toApplyLocal);
    if (result.needUpload) {
      _knownVersion = await _store.upload(encodeSnapshot(result.merged));
    } else {
      _knownVersion = version;
    }
    _cache = result.merged;
    // Dopo aver ricevuto dati dall'altro dispositivo, applica gli eventuali ricorrenti nuovi.
    if (result.changedLocal) await generateRecurrings(_db);
  }

  static String _msg(Object e) => e is StateError ? e.message : e.toString();

  @override
  void dispose() {
    _changes?.cancel();
    _debounce?.cancel();
    _periodic?.cancel();
    super.dispose();
  }
}

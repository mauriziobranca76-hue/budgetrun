/// Unione di due fotografie dei dati (dispositivo locale e file su Drive).
///
/// Regola: per ogni riga (stesso `id`, o stessa `key` per le impostazioni) vince
/// quella con `updatedAt` più recente; a parità resta quella locale. Le righe
/// cancellate restano nella fotografia con `deleted: true`, così la cancellazione
/// si propaga agli altri dispositivi invece di essere "ripristinata".
typedef Row = Map<String, dynamic>;
typedef Snapshot = Map<String, List<Row>>;

/// Nome tabella -> campo chiave.
const tableKeys = <String, String>{
  'accounts': 'id',
  'categories': 'id',
  'transactions': 'id',
  'budgets': 'id',
  'recurrings': 'id',
  'settings': 'key',
};

class MergeResult {
  MergeResult(this.merged, this.toApplyLocal, this.needUpload);

  /// Fotografia unita, da salvare su Drive.
  final Snapshot merged;

  /// Righe che vanno scritte nel database locale (nuove o più recenti da remoto).
  final Snapshot toApplyLocal;

  /// true se il file su Drive è diverso da [merged].
  final bool needUpload;

  bool get changedLocal => toApplyLocal.values.any((l) => l.isNotEmpty);
}

int _ts(Row r) => (r['updatedAt'] as num?)?.toInt() ?? 0;

MergeResult mergeSnapshots(Snapshot local, Snapshot? remote) {
  final merged = <String, List<Row>>{};
  final apply = <String, List<Row>>{};
  var needUpload = remote == null;

  for (final entry in tableKeys.entries) {
    final name = entry.key, key = entry.value;
    final l = {for (final r in local[name] ?? const <Row>[]) r[key].toString(): r};
    final rm = {for (final r in remote?[name] ?? const <Row>[]) r[key].toString(): r};
    final out = <Row>[], toLocal = <Row>[];

    for (final id in {...l.keys, ...rm.keys}) {
      final a = l[id], b = rm[id];
      if (a == null) {
        out.add(b!);
        toLocal.add(b);
      } else if (b == null) {
        out.add(a);
        needUpload = true;
      } else if (_ts(b) > _ts(a)) {
        out.add(b);
        toLocal.add(b);
      } else {
        out.add(a);
        if (_ts(a) > _ts(b)) needUpload = true;
      }
    }
    merged[name] = out;
    apply[name] = toLocal;
  }
  return MergeResult(merged, apply, needUpload);
}

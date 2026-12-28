import 'dart:convert';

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

bool _differs(Row a, Row b) => jsonEncode(_sorted(a)) != jsonEncode(_sorted(b));
Map<String, dynamic> _sorted(Row r) => {
  for (final k in (r.keys.toList()..sort())) k: r[k],
};
int _score(Row r) =>
    r.values.where((v) => v != null && v != '' && v != false).length;

int _ts(Row r) => (r['updatedAt'] as num?)?.toInt() ?? 0;

MergeResult mergeSnapshots(Snapshot local, Snapshot? remote) {
  final merged = <String, List<Row>>{};
  final apply = <String, List<Row>>{};
  var needUpload = remote == null;

  for (final entry in tableKeys.entries) {
    final name = entry.key, key = entry.value;
    final l = {
      for (final r in local[name] ?? const <Row>[]) r[key].toString(): r,
    };
    final rm = {
      for (final r in remote?[name] ?? const <Row>[]) r[key].toString(): r,
    };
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
      } else if (_ts(a) == _ts(b) && _score(a) != _score(b) && _differs(a, b)) {
        // Stesso orario ma contenuto diverso (es. una riga arrivata senza icona): vince quella con più dati,
        // così le due copie non restano diverse per sempre (a parità di dati resta la locale).
        final keepLocal = _score(a) > _score(b);
        out.add(keepLocal ? a : b);
        if (keepLocal) {
          needUpload = true;
        } else {
          toLocal.add(b);
        }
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

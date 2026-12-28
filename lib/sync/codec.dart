import 'dart:convert';
import 'dart:io';

import 'snapshot.dart';

/// Fotografia -> byte compressi (gzip) da salvare su Drive.
List<int> encodeSnapshot(Snapshot s) =>
    gzip.encode(utf8.encode(jsonEncode({'version': 1, ...s})));

/// Byte letti da Drive -> fotografia. Accetta anche JSON non compresso (formato
/// precedente), riconosciuto dai due byte iniziali di gzip (1f 8b).
Snapshot decodeSnapshot(List<int> bytes) {
  final isGzip = bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b;
  final text = utf8.decode(isGzip ? gzip.decode(bytes) : bytes);
  final j = jsonDecode(text) as Map<String, dynamic>;
  return {
    for (final k in tableKeys.keys)
      k: [
        for (final r in (j[k] as List? ?? const []))
          {
            if (k == 'transactions') ...{
              'planned': false,
              'holdPlanned': false,
            },
            if (k == 'transactions' || k == 'recurrings') 'saving': false,
            if (k == 'accounts') 'inReport': true,
            ...Map<String, dynamic>.from(r as Map),
          },
      ],
  };
}

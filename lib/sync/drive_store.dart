import 'dart:convert';

import 'package:http/http.dart' as http;

import 'drive_auth.dart';

/// Un file nella cartella nascosta dell'app (`appDataFolder`) su Google Drive.
class DriveStore {
  DriveStore(this._auth, {this.fileName = 'budgetrun-data.json.gz'});

  final DriveAuth _auth;
  final String fileName;
  String? _fileId;

  static const _api = 'https://www.googleapis.com/drive/v3';
  static const _upload = 'https://www.googleapis.com/upload/drive/v3';

  Future<http.Response> _send(
    String method,
    Uri url, {
    String? body,
    List<int>? bytes,
    String? contentType,
  }) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final req = http.Request(method, url)
        ..headers['Authorization'] = 'Bearer ${await _auth.accessToken()}';
      if (contentType != null) req.headers['Content-Type'] = contentType;
      if (body != null) req.body = body;
      if (bytes != null) req.bodyBytes = bytes;
      final res = await http.Response.fromStream(
        await req.send().timeout(const Duration(seconds: 60)),
      );
      if (res.statusCode == 401 && attempt == 0) {
        _auth.invalidateToken();
        continue;
      }
      if (res.statusCode == 404) _fileId = null;
      if (res.statusCode == 403 &&
          res.body.contains('ACCESS_TOKEN_SCOPE_INSUFFICIENT')) {
        throw StateError(
          'Manca il permesso su Google Drive: esci e accedi di nuovo lasciando spuntata la casella su Drive.',
        );
      }
      if (res.statusCode < 200 || res.statusCode > 299) {
        final snippet = res.body.length > 200
            ? res.body.substring(0, 200)
            : res.body;
        throw StateError('Google Drive: HTTP ${res.statusCode} $snippet');
      }
      return res;
    }
    throw StateError('Accesso a Google Drive non riuscito');
  }

  /// Impronta (md5) del file su Drive, o null se non esiste ancora.
  /// Una richiesta minuscola: permette di non scaricare il file se non è cambiato.
  Future<String?> remoteVersion() async {
    final url = Uri.parse('$_api/files').replace(
      queryParameters: {
        'spaces': 'appDataFolder',
        'q': "name='$fileName'",
        'fields': 'files(id,md5Checksum)',
      },
    );
    final files =
        (jsonDecode((await _send('GET', url)).body) as Map)['files'] as List? ??
        const [];
    if (files.isEmpty) {
      _fileId = null;
      return null;
    }
    final f = files.first as Map;
    _fileId = f['id'] as String;
    return (f['md5Checksum'] as String?) ?? 'unknown';
  }

  /// Contenuto del file (byte). Da chiamare dopo [remoteVersion].
  Future<List<int>?> download() async {
    final id = _fileId;
    if (id == null) return null;
    return (await _send(
      'GET',
      Uri.parse('$_api/files/$id?alt=media'),
    )).bodyBytes;
  }

  /// Carica [bytes] (crea il file se manca) e restituisce la nuova impronta.
  Future<String> upload(List<int> bytes) async {
    var id = _fileId;
    if (id == null) {
      final res = await _send(
        'POST',
        Uri.parse('$_api/files?fields=id'),
        body: jsonEncode({
          'name': fileName,
          'parents': ['appDataFolder'],
        }),
        contentType: 'application/json; charset=UTF-8',
      );
      id = _fileId = (jsonDecode(res.body) as Map)['id'] as String;
    }
    final res = await _send(
      'PATCH',
      Uri.parse('$_upload/files/$id?uploadType=media&fields=md5Checksum'),
      bytes: bytes,
      contentType: 'application/gzip',
    );
    return ((jsonDecode(res.body) as Map)['md5Checksum'] as String?) ??
        'unknown';
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'oauth_config.dart';

/// Accesso all'account Google e token per le API di Drive.
abstract class DriveAuth {
  /// Email dell'account collegato, null se non collegato.
  String? get email;
  bool get signedIn;

  /// Ripristina l'accesso precedente all'avvio.
  Future<void> restore();

  Future<void> signIn();
  Future<void> signOut();

  /// Token di accesso valido (rinnovato se serve).
  Future<String> accessToken();

  /// Da chiamare se l'API risponde 401: scarta il token in cache.
  void invalidateToken();

  static DriveAuth create() =>
      Platform.isAndroid ? AndroidDriveAuth() : DesktopDriveAuth();
}

Future<String?> _fetchEmail(String token) async {
  try {
    final r = await http.get(
      Uri.parse('https://openidconnect.googleapis.com/v1/userinfo'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (r.statusCode == 200)
      return (jsonDecode(r.body) as Map)['email'] as String?;
  } catch (_) {}
  return null;
}

// ---------------------------------------------------------------- Android

/// Android: Google Play Services (AuthorizationClient). L'app è riconosciuta dal nome del
/// pacchetto e dall'impronta SHA-1 della firma (client "Android" nel progetto Google Cloud).
class AndroidDriveAuth implements DriveAuth {
  String? _email;
  bool _signedIn = false;
  bool _initialized = false;
  String? _token;
  DateTime _expiry = DateTime.fromMillisecondsSinceEpoch(0);

  Future<File> _file() async => File(
    p.join(
      (await getApplicationSupportDirectory()).path,
      'google-account.json',
    ),
  );

  @override
  Future<void> restore() async {
    final f = await _file();
    if (await f.exists()) {
      try {
        final j = jsonDecode(await f.readAsString()) as Map;
        _email = j['email'] as String?;
        _signedIn = true;
      } catch (_) {}
    }
  }

  Future<void> _init() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize();
    _initialized = true;
  }

  @override
  String? get email => _signedIn ? (_email ?? 'Account Google') : null;

  @override
  bool get signedIn => _signedIn;

  @override
  Future<void> signIn() async {
    await _init();
    final authz = await GoogleSignIn.instance.authorizationClient
        .authorizeScopes(OAuthConfig.scopes);
    _token = authz.accessToken;
    _expiry = DateTime.now().add(const Duration(minutes: 50));
    _email = await _fetchEmail(authz.accessToken);
    _signedIn = true;
    await (await _file()).writeAsString(jsonEncode({'email': _email}));
  }

  @override
  Future<void> signOut() async {
    try {
      await _init();
      if (_token != null) {
        await GoogleSignIn.instance.authorizationClient.clearAuthorizationToken(
          accessToken: _token!,
        );
      }
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    _token = null;
    _signedIn = false;
    _email = null;
    final f = await _file();
    if (await f.exists()) await f.delete();
  }

  @override
  Future<String> accessToken() async {
    if (!_signedIn) throw StateError('Non collegato a Google');
    if (_token != null && DateTime.now().isBefore(_expiry)) return _token!;
    await _init();
    // Rinnovo in silenzio; se il permesso è stato revocato serve un nuovo accesso.
    final authz =
        await GoogleSignIn.instance.authorizationClient.authorizationForScopes(
          OAuthConfig.scopes,
        ) ??
        await GoogleSignIn.instance.authorizationClient.authorizeScopes(
          OAuthConfig.scopes,
        );
    _token = authz.accessToken;
    _expiry = DateTime.now().add(const Duration(minutes: 50));
    return _token!;
  }

  @override
  void invalidateToken() => _token = null;
}

// ---------------------------------------------------------------- Desktop

/// Desktop: OAuth 2.0 per app installate (browser di sistema + redirect su 127.0.0.1 + PKCE).
class DesktopDriveAuth implements DriveAuth {
  String? _refresh;
  String? _email;
  String? _token;
  DateTime _expiry = DateTime.fromMillisecondsSinceEpoch(0);

  Future<File> _file() async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, 'google-account.json'));
  }

  @override
  Future<void> restore() async {
    final f = await _file();
    if (await f.exists()) {
      try {
        final j = jsonDecode(await f.readAsString()) as Map;
        _refresh = j['refreshToken'] as String?;
        _email = j['email'] as String?;
      } catch (_) {}
    }
  }

  Future<void> _save() async {
    final f = await _file();
    await f.writeAsString(
      jsonEncode({'refreshToken': _refresh, 'email': _email}),
    );
    // Contiene il refresh token: leggibile solo dall'utente.
    if (!Platform.isWindows) await Process.run('chmod', ['600', f.path]);
  }

  @override
  String? get email => _refresh == null ? null : (_email ?? 'Account Google');

  @override
  bool get signedIn => _refresh != null;

  static String _rand(int bytes) {
    final r = Random.secure();
    return base64UrlEncode(List.generate(bytes, (_) => r.nextInt(256)))
        .replaceAll('=', '');
  }

  @override
  Future<void> signIn() async {
    if (!OAuthConfig.desktopConfigured) {
      throw StateError(
        'ID client Google mancante: compila con --dart-define-from-file=google-oauth.json',
      );
    }
    final verifier = _rand(64);
    final challenge = base64UrlEncode(
      sha256.convert(utf8.encode(verifier)).bytes,
    ).replaceAll('=', '');
    final state = _rand(24);

    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final done = Completer<Map<String, String>>();
    server.listen((req) async {
      final q = req.uri.queryParameters;
      final ok = q['code'] != null && q['state'] == state;
      req.response.headers.contentType = ContentType.html;
      req.response.write(
        '<html><head><meta charset="utf-8"><title>BudgetRun</title></head>'
        '<body style="font-family:sans-serif;text-align:center;padding-top:80px">'
        '<h1>${ok ? 'Accesso completato' : 'Accesso non riuscito'}</h1>'
        '<p>${ok ? 'Puoi chiudere questa scheda e tornare a BudgetRun.' : (q['error'] ?? 'Richiesta non valida')}</p>'
        '</body></html>',
      );
      await req.response.close();
      if ((q['code'] != null || q['error'] != null) && !done.isCompleted)
        done.complete(q);
    });

    try {
      final redirect = 'http://127.0.0.1:${server.port}';
      final url = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
        'client_id': OAuthConfig.desktopClientId,
        'redirect_uri': redirect,
        'response_type': 'code',
        'scope': OAuthConfig.scopes.join(' '),
        'code_challenge': challenge,
        'code_challenge_method': 'S256',
        'state': state,
        'access_type': 'offline',
        'prompt': 'consent',
      });
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw StateError('Impossibile aprire il browser');
      }
      final params = await done.future.timeout(const Duration(minutes: 5));
      if (params['error'] != null) throw StateError(params['error']!);
      if (params['state'] != state)
        throw StateError('Risposta non valida (state)');

      final res = await http.post(
        Uri.parse('https://oauth2.googleapis.com/token'),
        body: {
          'client_id': OAuthConfig.desktopClientId,
          'client_secret': OAuthConfig.desktopClientSecret,
          'code': params['code']!,
          'code_verifier': verifier,
          'redirect_uri': redirect,
          'grant_type': 'authorization_code',
        },
      );
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode != 200)
        throw StateError(
          (j['error_description'] ?? j['error'] ?? 'HTTP ${res.statusCode}')
              .toString(),
        );

      final granted = ((j['scope'] as String?) ?? '').split(' ');
      final refresh = j['refresh_token'] as String?;
      if (refresh == null)
        throw StateError('Google non ha restituito il refresh token');
      if (!granted.contains(OAuthConfig.driveScope)) {
        await _revoke(refresh);
        throw StateError(
          'Non hai concesso l\'accesso a Google Drive: ripeti l\'accesso e lascia spuntata la casella su Drive.',
        );
      }
      _refresh = refresh;
      _token = j['access_token'] as String;
      _expiry = DateTime.now().add(
        Duration(seconds: ((j['expires_in'] as num?) ?? 3600).toInt() - 60),
      );
      _email = await _fetchEmail(_token!);
      await _save();
    } finally {
      await server.close(force: true);
    }
  }

  Future<void> _revoke(String token) async {
    try {
      await http.post(
        Uri.parse('https://oauth2.googleapis.com/revoke'),
        body: {'token': token},
      );
    } catch (_) {}
  }

  @override
  Future<void> signOut() async {
    final t = _refresh;
    _refresh = null;
    _token = null;
    _email = null;
    final f = await _file();
    if (await f.exists()) await f.delete();
    if (t != null) await _revoke(t);
  }

  @override
  Future<String> accessToken() async {
    if (_token != null && DateTime.now().isBefore(_expiry)) return _token!;
    final r = _refresh;
    if (r == null) throw StateError('Non collegato a Google');
    final res = await http.post(
      Uri.parse('https://oauth2.googleapis.com/token'),
      body: {
        'client_id': OAuthConfig.desktopClientId,
        'client_secret': OAuthConfig.desktopClientSecret,
        'refresh_token': r,
        'grant_type': 'refresh_token',
      },
    );
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 200)
      throw StateError(
        (j['error_description'] ?? j['error'] ?? 'Rinnovo accesso non riuscito')
            .toString(),
      );
    _token = j['access_token'] as String;
    _expiry = DateTime.now().add(
      Duration(seconds: ((j['expires_in'] as num?) ?? 3600).toInt() - 60),
    );
    return _token!;
  }

  @override
  void invalidateToken() => _token = null;
}

/// ID client OAuth, iniettati in fase di compilazione:
///
///   flutter run --dart-define-from-file=google-oauth.json
///
/// `google-oauth.json` è locale e non versionato (vedi `google-oauth.example.json`).
/// Per le app desktop Google considera ID e secret non segreti: la sicurezza
/// dell'accesso è data da PKCE.
class OAuthConfig {
  static const desktopClientId = String.fromEnvironment(
    'GOOGLE_DESKTOP_CLIENT_ID',
  );
  static const desktopClientSecret = String.fromEnvironment(
    'GOOGLE_DESKTOP_CLIENT_SECRET',
  );

  /// Permesso che dà accesso SOLO alla cartella nascosta dell'app su Drive.
  static const driveScope = 'https://www.googleapis.com/auth/drive.appdata';
  static const scopes = ['openid', 'email', driveScope];

  static bool get desktopConfigured => desktopClientId.isNotEmpty;
}

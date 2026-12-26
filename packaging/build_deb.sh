#!/usr/bin/env bash
# Costruisce il pacchetto .deb di BudgetRun (Linux x64).
# Uso: packaging/build_deb.sh        (dalla cartella del progetto)
# Serve google-oauth.json nella cartella del progetto: i client ID vengono compilati nell'app.
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="$(grep -m1 '^version:' pubspec.yaml | sed 's/version: *//; s/+.*//')"
OUT="build/deb"
PKG="$OUT/budgetrun_${VERSION}_amd64"

[ -f google-oauth.json ] || { echo "Manca google-oauth.json (vedi google-oauth.example.json)"; exit 1; }

flutter build linux --release --dart-define-from-file=google-oauth.json

rm -rf "$PKG"
mkdir -p "$PKG/DEBIAN" "$PKG/opt/budgetrun" "$PKG/usr/bin" "$PKG/usr/share/applications" "$PKG/usr/share/pixmaps"
cp -r build/linux/x64/release/bundle/. "$PKG/opt/budgetrun/"
ln -s /opt/budgetrun/budgetrun "$PKG/usr/bin/budgetrun"
cp packaging/debian/it.branca.budgetrun.desktop "$PKG/usr/share/applications/"
for n in 16 24 32 48 64 128 256 512; do
  mkdir -p "$PKG/usr/share/icons/hicolor/${n}x${n}/apps"
  cp "assets/icon/icon-$n.png" "$PKG/usr/share/icons/hicolor/${n}x${n}/apps/budgetrun.png"
done

cp assets/icon/icon-128.png "$PKG/usr/share/pixmaps/budgetrun.png"

SIZE_KB="$(du -sk "$PKG" | cut -f1)"
cat > "$PKG/DEBIAN/control" <<CTRL
Package: budgetrun
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: amd64
Installed-Size: ${SIZE_KB}
Depends: libgtk-3-0, libc6
Maintainer: BudgetRun <noreply@example.com>
Description: Gestione delle spese mensili
 Conti, movimenti, categorie, budget e report con mese di competenza
 personalizzabile e sincronizzazione tramite Google Drive.
CTRL

cat > "$PKG/DEBIAN/postinst" <<'POST'
#!/bin/sh
set -e
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database -q /usr/share/applications || true
exit 0
POST
cp "$PKG/DEBIAN/postinst" "$PKG/DEBIAN/postrm"
chmod 755 "$PKG/DEBIAN/postinst" "$PKG/DEBIAN/postrm"

fakeroot dpkg-deb --build "$PKG" "$OUT/budgetrun_${VERSION}_amd64.deb"
echo "Creato: $OUT/budgetrun_${VERSION}_amd64.deb"

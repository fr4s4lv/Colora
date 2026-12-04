#!/bin/bash
# Prepara il progetto Colora su Mac (iOS/iPadOS + macOS) e, se serve, anche Windows.
# Uso: aprire il Terminale nella cartella del progetto e lanciare:  bash prepara_mac.sh
set -e
cd "$(dirname "$0")"

echo "▶ Creo le cartelle delle piattaforme (iOS, macOS, Windows)…"
flutter create --platforms=ios,macos,windows --org it.colora --project-name colora .

PB=/usr/libexec/PlistBuddy
setbool () { $PB -c "Set :$2 $3" "$1" 2>/dev/null || $PB -c "Add :$2 bool $3" "$1"; }
setstr ()  { $PB -c "Set :$2 $3" "$1" 2>/dev/null || $PB -c "Add :$2 string $3" "$1"; }

echo "▶ Permessi macOS (apertura/salvataggio file e download da internet)…"
for f in macos/Runner/DebugProfile.entitlements macos/Runner/Release.entitlements; do
  setbool "$f" com.apple.security.files.user-selected.read-write true
  setbool "$f" com.apple.security.network.client true
done

echo "▶ Impostazioni iOS/iPadOS…"
PL=ios/Runner/Info.plist
setstr  "$PL" CFBundleDisplayName "Colora"
setstr  "$PL" NSPhotoLibraryUsageDescription "Colora apre le immagini da colorare dalla libreria Foto."
setstr  "$PL" NSPhotoLibraryAddUsageDescription "Colora salva i disegni nella libreria Foto."
setbool "$PL" UIFileSharingEnabled true
setbool "$PL" LSSupportsOpeningDocumentsInPlace true

echo "▶ Nome dell'app su macOS…"
sed -i '' 's/^PRODUCT_NAME = .*/PRODUCT_NAME = Colora/' macos/Runner/Configs/AppInfo.xcconfig || true

echo "▶ Scarico i pacchetti…"
flutter pub get

echo ""
echo "✅ Fatto. Ora puoi:"
echo "   • iPad/iPhone collegato:  flutter run -d <dispositivo>   (oppure apri ios/Runner.xcworkspace in Xcode)"
echo "   • Mac:                    flutter run -d macos   oppure   flutter build macos --release"
echo "   • IPA per LiveContainer:  bash make_ipa.sh"

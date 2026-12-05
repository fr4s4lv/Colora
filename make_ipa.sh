#!/bin/bash
# Crea Pictura.ipa (non firmato) da installare con LiveContainer / SideStore / AltStore.
set -e
cd "$(dirname "$0")"
flutter build ios --release --no-codesign
rm -rf build/ipa_tmp && mkdir -p build/ipa_tmp/Payload
cp -R build/ios/iphoneos/Runner.app build/ipa_tmp/Payload/
(cd build/ipa_tmp && zip -qry ../../Pictura.ipa Payload)
rm -rf build/ipa_tmp
echo "✅ Creato: $(pwd)/Pictura.ipa"

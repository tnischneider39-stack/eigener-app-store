#!/usr/bin/env bash
# Erzeugt den Repository-Index neu, nachdem APKs in repo/ abgelegt wurden.
# Aufruf aus dem Projektordner: ./scripts/update.sh
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v fdroid >/dev/null 2>&1; then
  echo "fdroidserver fehlt. Installation: pip install fdroidserver"
  exit 1
fi

# APK-Metadaten aus den APKs übernehmen und Index erzeugen/signieren
fdroid update --create-metadata
fdroid update

echo "Fertig. Inhalt von repo/ auf den Webspace hochladen."

# Eigener App Store (F-Droid-Repository auf GitHub)

Mit diesem Ordner betreibst du einen eigenen App-Store für Android. Nutzer
installieren den kostenlosen F-Droid-Client, fügen deine Repository-Adresse
hinzu und sehen dort deine Apps.

## Ordnerstruktur

- `config.yml`: Einstellungen (Adresse, Name, Schlüssel)
- `metadata/`: eine YAML-Datei pro App (Name, Beschreibung, Quellcode-Link)
- `repo/`: hier kommen die signierten APKs und der Index hinein. Diesen Ordner hochladen.
- `keys/`: Schlüsselspeicher. **Nicht veröffentlichen.**
- `scripts/update.sh`: erzeugt den Index neu

## Einrichtung (einmalig)

1. **Webspace mit HTTPS** bereitstellen. Die Adresse trägst du in `config.yml` bei `repo_url` ein.
2. **Schlüssel erzeugen** (im Projektordner):
   ```
   keytool -genkey -v -keystore keys/keystore.p12 -storetype PKCS12 -keyalg RSA -keysize 4096 -validity 10000 -alias mein-store
   ```
   Passwörter in `config.yml` eintragen. Den Schlüssel sicher aufbewahren, ein Verlust bedeutet, dass Nutzer Updates nicht mehr installieren können.
3. **fdroidserver installieren:** `pip install fdroidserver` (Python 3 nötig).
4. **Metadaten anpassen:** In `metadata/` Paketnamen (`applicationId` aus `build.gradle`) und Links eintragen. Die Dateinamen müssen dem Paketnamen entsprechen, also z. B. `com.example.lernapp.yml` umbenennen.

## Neue Version einer App veröffentlichen

1. APK **mit demselben Schlüssel signieren**, mit dem die App gebaut wird (Release-Build aus Android Studio).
2. APK nach `repo/` kopieren.
3. `./scripts/update.sh` ausführen.
4. Den Inhalt von `repo/` auf den Webspace hochladen.

## Wichtig

- Die Apps müssen signiert sein. Ein Update funktioniert nur, wenn es mit demselben Schlüssel signiert ist wie die Vorversion.
- Auf Nutzer-Handys muss die Installation aus unbekannten Quellen für F-Droid erlaubt sein. F-Droid fragt dabei selbst nach.
- Die Paketnamen in `metadata/` sind Platzhalter (`com.example.*`) und müssen angepasst werden.
- Bei Problemen die Ausgabe von `fdroid update` prüfen. Die Fehlermeldungen sind meist eindeutig.

## Veröffentlichung über GitHub Actions

Die Datei `.github/workflows/publish.yml` baut den Index bei jedem Push auf `main`
und veröffentlicht ihn über GitHub Pages.

Einmalig einrichten:
1. In den Repo-Einstellungen unter **Pages** als Quelle **GitHub Actions** wählen.
2. Den Schlüssel als Base64 in ein Secret legen:
   `base64 -w0 keys/keystore.p12` → Secret `FDROID_KEYSTORE_B64`
3. Das Passwort als Secret `FDROID_KEYSTORE_PASS` anlegen.
4. Signierte APKs nach `repo/` committen und pushen.

Achtung: `keys/` darf nicht ins Repository. Die Datei `.gitignore` schließt sie aus.

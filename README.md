# discourse-file-drive

Ein Download-Bereich für Discourse mit Ordnern und Dateien, ähnlich wie Google Drive.
Er ist unter `https://dein-forum.de/drive` erreichbar und als Link „Downloads“ in der Seitenleiste.

## Funktionen

- Ordner und Unterordner mit „Brotkrümel“-Navigation
- Dateiliste mit Symbol, Größe, Datum, Uploader und Download-Button
- Mehrere Dateien auf einmal hochladen
- Rechte über Gruppen:
  - `file drive view groups`: wer sehen und herunterladen darf (Standard: alle angemeldeten Nutzer)
  - `file drive upload groups`: wer Ordner anlegen, hochladen und löschen darf (Standard: Admins und Moderatoren)

## Installation (selbst gehostet, Docker)

### Variante A: über ein Git-Repository (empfohlen)

1. Lege den Ordner `discourse-file-drive` in ein eigenes Git-Repository (z. B. auf GitHub).
2. Trage es in `/var/discourse/containers/app.yml` unter `hooks:` ein:

   ```yaml
   hooks:
     after_code:
       - exec:
           cd: $home/plugins
           cmd:
             - git clone https://github.com/discourse/docker_manager.git
             - git clone https://github.com/0eiki0/cs-docs.git discourse-file-drive
   ```

3. Baue das Forum neu:

   ```bash
   cd /var/discourse && ./launcher rebuild app
   ```

### Variante B: ohne Git-Repository

1. Kopiere den Ordner auf den Server nach `/var/discourse/shared/standalone/discourse-file-drive`.
2. Ergänze in der `app.yml` bei `after_code` → `cmd`:

   ```yaml
             - cp -r /shared/discourse-file-drive $home/plugins/
   ```

3. Baue mit `./launcher rebuild app` neu.

## Einrichtung

1. Öffne **Admin → Einstellungen** und suche nach `file drive`.
2. Aktiviere `file drive enabled`.
3. Wähle unter `file drive upload groups` die Gruppen, die hochladen dürfen.
4. Lade die Seite neu und öffne „Downloads“ in der Seitenleiste.

## Wichtig zu wissen

- **Erlaubte Dateitypen und Größe** richten sich nach den normalen Discourse-Einstellungen
  `authorized extensions` und `max attachment size kb`.
- Bei großen Dateien muss evtl. auch das Upload-Limit von nginx steigen. In der `app.yml` unter `env:`
  z. B. `UPLOAD_SIZE: 200m` setzen und neu bauen.
- Bilder können von Discourse beim Hochladen optimiert (verkleinert/komprimiert) werden.
- Mit aktiviertem `secure uploads` wurde das Plugin nicht getestet.
- Ordner lassen sich nur löschen, wenn sie leer sind.
- Benötigt eine aktuelle Discourse-Version (3.3 oder neuer).

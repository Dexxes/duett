# Duett – Stream-Kommentar-Webinterface

Webinterface für gemeinsames Kommentieren mit Zeitstempel: ARD-/ZDF-/Arte-/
3sat-Mediathek-/m3u8-Videos, Spotify-Tracks/Alben/Playlists, YouTube-Videos/
Playlists, TikTok-Videos und Instagram-Reels/-Posts lassen sich beliebig zu einer
Playlist pro Session mischen. Per Share-Link können Zuschauer:innen Stellen
mit Zeitstempel kommentieren und aufeinander antworten. Keine Logins – nur
ein frei gewählter Anzeigename, der im Browser gemerkt wird.

## Lokal starten (ohne Docker)

```bash
npm install
npm start
```

Der Server läuft dann auf `http://localhost:3003`.

## Mit Docker

```bash
docker build -t duett .
docker run -d \
  --name duett \
  -p 3003:3003 \
  -v duett_data:/app/data \
  --restart unless-stopped \
  duett
```

Das Volume `duett_data` sorgt dafür, dass die SQLite-Datenbank
(`/app/data/app.db`) Container-Neustarts übersteht.

### docker-compose

Im Repo liegt eine fertige `docker-compose.yml` (entspricht `start.sh`,
inkl. `BASE_PATH=/duett`):

```bash
docker compose up -d --build   # bauen + starten
docker compose logs -f         # Logs ansehen
docker compose down            # stoppen + Container entfernen
```

Einstellungen lassen sich per Umgebungsvariable oder `.env`-Datei neben der
Compose-Datei überschreiben, z. B.:

```env
DUETT_PORT=3003
BASE_PATH=/duett        # leer lassen für Betrieb auf der Domain-Wurzel
OVERVIEW_PASSWORD=geheim
DUETT_DATA=./volume     # Ordner statt Volume `duett_data` für die Datenbank
```

Das Volume heißt fest `duett_data`, ein mit `docker run` angelegtes
bestehendes Volume wird also weiterverwendet. Vor dem ersten
`docker compose up` einen per `start.sh` gestarteten Container mit
`stop.sh` entfernen, da beide den Namen `duett` nutzen.

## Datenschutzerklärung

Unter `/datenschutz` liegt die Datenschutzerklärung, verlinkt am Fuß jeder
Seite. Die Angaben zur verantwortlichen Person kommen aus Umgebungsvariablen
(z. B. in der `.env` neben der Compose-Datei), damit sie nicht im Repository
stehen. Bei Nutzung von `start.sh` müssen sie in der Shell exportiert sein.

```env
PRIVACY_NAME="Vorname Nachname"
PRIVACY_ADDRESS="Straße 1, 12345 Ort"
PRIVACY_EMAIL=kontakt@example.org
PRIVACY_LOG_RETENTION="7 Tage"   # Speicherdauer der Webserver-Logs
```

Ohne diese Werte zeigt die Seite sichtbare Platzhalter. Ändert sich, welche
Daten Duett speichert oder welche Dienste es einbindet, muss
`public/datenschutz.html` angepasst werden.

## Nutzung

1. Auf der Startseite (`/`) führt ein dreischrittiger Assistent durchs Anlegen:
   Titel → optional eine erste Quelle (ARD-, ZDF-, Arte-, 3sat-/m3u8-
   Link, Spotify, YouTube, TikTok oder Instagram – auch komplett
   überspringbar) → optional Kurzlink/Passwort. Es gibt keine
   Pflicht-Erstquelle: eine Session lässt sich auch leer anlegen und danach
   beliebig befüllen.
2. Nach dem Anlegen werden zwei Links angezeigt:
   - **Share-Link** (`/s/<id>`) – zum Teilen mit allen, die kommentieren sollen.
   - **Admin-Link** (`/s/<id>?admin=<token>`) – erlaubt zusätzlich das Löschen
     beliebiger Kommentare und der gesamten Session. Nicht weitergeben!
3. Auf der Session-Seite: aktives Playlist-Item abspielen, per Button
   „Kommentar an aktueller Stelle" einen Zeitstempel-Kommentar hinterlassen,
   auf Kommentare antworten, per Klick auf einen Zeitstempel dorthin springen.
   Über „+ Hinzufügen" lassen sich jederzeit weitere Quellen ergänzen – auch
   von anderen Betrachtenden mit dem Share-Link, nicht nur vom Admin. Enthält
   eine Playlist mehr als ein Item, werden Kommentare nach Item gruppiert
   angezeigt (Gruppenkopf mit Icon + Titel, Klick springt zum Item); innerhalb
   einer Gruppe stehen sie in zeitlicher Reihenfolge. Bei sehr vielen Kommentaren
   werden sie beim Scrollen nach und nach aufgebaut.
4. Neue Kommentare anderer Nutzer:innen erscheinen automatisch (Polling alle 10 s).
5. Wer einen Kommentar selbst verfasst hat, kann ihn über "bearbeiten" nachträglich
   ändern oder löschen – die Berechtigung dafür wird allein am aktuell eingestellten
   Anzeigenamen festgemacht (kein Login, kein Token: passt der Name, gilt der
   Kommentar als eigener, geräteübergreifend). Kehrseite: wer denselben Namen wie
   jemand anderes wählt, kann auch dessen Kommentare bearbeiten/löschen. Jede
   Person bekommt automatisch eine feste Farbe zur Wiedererkennung.
6. Der Vollbild-Button (⛶) neben den Sprung-Buttons öffnet einen Theater-Modus:
   auf breiten Bildschirmen Player links, Kommentare rechts; auf schmalen
   Bildschirmen gestapelt. Marker-Leiste, Sprung-zu-Timecode und Vollbildmodus
   funktionieren für jeden Provider außer Instagram (das liefert keine
   Positionsangabe).
7. Eine Liste aller Streams gibt es nicht mehr auf der Startseite (siehe
   „Übersichtsseite" unten für die passwortgeschützte Alternative).
8. Kommentare lassen sich per Button als „gelesen“ markieren; der Gelesen/
   Ungelesen-Status wird serverseitig gespeichert (Tabelle `comment_read_status`)
   und – wie Bearbeitungsrechte und Reactions auch – allein über den aktuell
   eingestellten Anzeigenamen zugeordnet, nicht über ein Gerät/Browser (kein
   Login, kein Token). Er ist damit geräteübergreifend verfügbar, sobald
   derselbe Name verwendet wird; Kehrseite wie überall sonst im Projekt: wer
   denselben Namen wie jemand anderes wählt, sieht auch dessen Gelesen-Status.
   Eigene Kommentare gelten automatisch als gelesen. Ungelesene Kommentare
   tragen eine Pille in der eigenen Farbe im Kopf (Klick markiert als gelesen).
   Bei mehreren Playlist-Einträgen markiert die Pille in der Titelleiste alle
   Kommentare und Antworten zu diesem Titel auf einmal. Bearbeiten, Löschen und
   das Umschalten des Gelesen-Status liegen im ⋯-Menü der Karte.

In allen Kommentarfeldern schlägt `:` passende Emojis vor (Pfeiltasten, Enter
oder Tab übernimmt, Esc schließt). Gesucht wird nach Shortcodes wie in Slack
und nach deutschen Begriffen; ein vollständiges `:fire:` wird direkt ersetzt.

## Zeitleiste und Farben

Die Zeitleiste unter dem Player zeigt alle Kommentare des aktuellen Elements
als Punkte: eigene oberhalb der Linie, die der anderen darunter. Die Linie
selbst lässt sich ziehen. Bei bis zu zwei Personen stehen die Namen links, ab
drei nur noch im Tooltip (Hover, Tastaturfokus oder Antippen). Die Oberfläche
übernimmt als Akzentfarbe die selbst gewählte Farbe. Die Schriften (Manrope,
Bricolage Grotesque, SIL OFL) liegen in `public/fonts`.

## Reverse-Proxy unter einem Unterpfad (z. B. /duett/)

Die App unterstützt Hosting unter einem Unterpfad einer bestehenden Domain
über die Env-Var `BASE_PATH`. Voraussetzung: der Proxy entfernt das Präfix,
bevor er die Anfrage an den Container weiterleitet.

```bash
docker run -d \
  --name duett \
  -p 3003:3003 \
  -v duett_data:/app/data \
  -e BASE_PATH=/duett \
  --restart unless-stopped \
  duett
```

Apache-Konfiguration (`mod_proxy` und `mod_proxy_http` müssen aktiv sein):

```apache
ProxyPreserveHost On
ProxyPass /duett/ http://192.168.2.189:3003/
ProxyPassReverse /duett/ http://192.168.2.189:3003/

# Aufruf ohne trailing slash auf die Variante mit Slash umleiten,
# sonst funktioniert die relative Pfadauflösung im Browser nicht:
RedirectMatch ^/duett$ /duett/
```

Ohne `BASE_PATH` erzeugt der Server absolute Pfade und Share-Links relativ zu
`/` – das funktioniert nur, wenn die App auf der Domain-Wurzel oder einer
eigenen (Sub-)Domain läuft. Mit `BASE_PATH=/duett` gilt:

- Der `<base href>`-Tag in den HTML-Seiten wird auf `/duett/` gesetzt, sodass
  alle relativen Asset- und API-Pfade korrekt aufgelöst werden.
- `share_url`/`admin_url` werden mit `/duett`-Präfix ausgegeben, sodass
  geteilte Links direkt funktionieren.

**Wichtig:** `BASE_PATH` muss zum tatsächlichen Proxy-Präfix passen. Bei einer
Änderung des Präfixes muss der Container mit neuem `BASE_PATH`-Wert neu
gestartet werden.

## Wichtig: CORS beim m3u8-Host

Der Server, der die m3u8-Playlist und die Video-Segmente ausliefert, muss
Cross-Origin-Requests erlauben, sonst kann `hls.js` im Browser die Datei nicht
laden. Der Host muss mindestens folgenden Header setzen:

```
Access-Control-Allow-Origin: *
```

(oder spezifisch auf die Domain, unter der Duett läuft). Bei nginx z. B.:

```nginx
location ~ \.(m3u8|ts)$ {
    add_header Access-Control-Allow-Origin *;
}
```

Ohne diesen Header schlägt das Laden des Streams im Browser fehl, auch wenn
die URL direkt im Browser aufrufbar erscheint.

## Playlist-Provider: ARD/ZDF/Arte/3sat/m3u8, Spotify, YouTube, TikTok, Instagram

Jede Session ist eine Playlist, die beliebig viele Items beliebiger Provider
mischen kann – ARD-/ZDF-/Arte-/3sat-/m3u8-Videos sind dabei ein Provider unter
mehreren, kein eigener Session-Typ mehr (frühere Versionen kannten eine feste
Wahl zwischen „ARD-Mediathek" und „Content-Mix"; das ist inzwischen zu einem
einzigen, einheitlichen Modell verschmolzen – keine Funktion ist dabei
verloren gegangen). Kommentare hängen am jeweils aktiven Playlist-Item
(Video/Song/Reel) statt an einem einzigen globalen Timecode.

- Erste Quelle beim Anlegen ist optional: ein ARD-, ZDF-, Arte-, 3sat-/
  m3u8-, Spotify-, YouTube-, TikTok- oder Instagram-Link (Track/Video,
  Album/Playlist bei Spotify/YouTube; ARD/ZDF/Arte/3sat/TikTok/Instagram sind immer ein
  einzelnes Video/Reel/Post). Eine Session lässt sich auch ganz ohne
  Erstquelle anlegen. Weitere Quellen lassen sich jederzeit über
  „+ Hinzufügen" auf der Session-Seite ergänzen – auch von anderen
  Betrachtenden mit dem Share-Link, nicht nur vom Admin. Ein roher m3u8-/
  Video-Link ohne erkannten Anbieter wird ebenfalls als ARD/Video-Item
  übernommen (Titel wird aus dem letzten URL-Pfadsegment abgeleitet). ZDF-
  Links (zdf.de/video/… oder zdf.de/play/…) werden serverseitig über die
  öffentliche ZDF-API zu einem m3u8-Link aufgelöst, genau wie ARD-Mediathek-
  Links – kein API-Key nötig.
  Arte-Links (arte.tv/<sprache>/videos/<ID>/…) laufen über die öffentliche
  Arte-Player-API (bevorzugt wird die Fassung ohne Audiodeskription), 3sat-
  Links (3sat.de/…/<name>.html) über den auf der Videoseite eingebetteten
  ZDF-Player – beides ebenfalls ohne API-Key. Wie bei ARD/ZDF werden
  abgelaufene Stream-Links bei einem Ladefehler automatisch neu aufgelöst.
- Spotify-Playlists/Alben werden serverseitig komplett aufgelöst (alle
  enthaltenen Tracks), YouTube-Playlists clientseitig im Browser (über die
  offizielle YouTube-IFrame-Player-API), TikTok-Videos und Instagram-
  Reels/-Posts serverseitig über die jeweils öffentlichen, tokenlosen
  oEmbed-Endpunkte. Keine der vier Auflösungen braucht einen API-Key oder
  Zugangsdaten (Instagrams oEmbed verlangte bis Juni 2026 einen
  Meta-App-Access-Token – das hat Meta seitdem zurückgenommen). TikTok-
  Kurzlinks (`vm.tiktok.com/…`, `vt.tiktok.com/…`) werden dabei automatisch
  auf die kanonische Video-URL aufgelöst.
- Wiedergabe läuft automatisch weiter zum nächsten Item, auch beim Wechsel
  zwischen Spotify-, YouTube- und TikTok-Playern. TikTok-Videos werden über
  den offiziellen TikTok Embed Player gesteuert (eigenes Iframe pro Item,
  da dieser Player kein "lade neues Video" kennt). **Instagram-Reels/-Posts
  bilden eine Ausnahme:** Instagrams öffentliches `embed.js` bietet keine
  Steuerung von außen (kein Play/Pause/Seek, kein Ende-Signal) – hier gibt
  es deshalb keinen automatischen Wechsel zum nächsten Item, stattdessen
  einfach den „Nächstes ⏭"-Button nutzen.
- **Spotify-Hinweis:** Volle Wiedergabe erfordert Spotify Premium und Login im
  selben Browser – ohne das spielt Spotify nur eine kurze Vorschau
  (technische Grenze von Spotifys Embed-Player, keine Duett-Einschränkung).
  YouTube-, TikTok- und Instagram-Inhalte spielen immer vollständig.
- Instagram-Reels/-Posts müssen öffentlich sein (private/altersbeschränkte
  Accounts oder Accounts mit deaktivierten Embeds funktionieren nicht) –
  dieselbe Einschränkung gilt für jeden Instagram-Embed im Web, nicht nur
  für Duett.
- Instagram-Items zeigen in der Playlist-Leiste nur einen generischen Titel
  (z. B. „Instagram-Reel · abc123") und kein Vorschaubild – Instagrams
  tokenloser oEmbed-Zugriff liefert (anders als bei TikTok) keinen echten
  Post-Titel, Autor oder Thumbnail; das eigentliche Reel/Bild erscheint erst
  beim Abspielen selbst.
- Playlist-Elemente lassen sich von allen mit Zugriff auf die Session einzeln wieder entfernen.
- Enthält ein Kommentar oder eine Antwort selbst einen Spotify-, YouTube-,
  TikTok- oder Instagram-Link, wird der zugehörige Titel beim Absenden
  automatisch der Playlist hinzugefügt (kein Duplikat, falls er schon
  enthalten ist). Der Link erscheint danach im Kommentar als Verlinkung zum
  Playlist-Item statt als externer Link – ein Klick scrollt in der
  Playlist-Leiste dorthin. Kommentare zu Instagram-Items haben dabei keinen
  Timecode (Instagram liefert keine Positionsangabe) – reine
  Item-Kommentare ohne Zeitbezug.

## Optionaler Passwortschutz pro Session

Beim Anlegen einer Session fragt die Startseite standardmäßig nach einem
Passwort (Feld „Passwort für diese Session“, leer lassen für offenen
Zugriff). Zusätzlich lässt sich über den Admin-Link (`?admin=<token>`) im
Menü „Session-Einstellungen“ (oben rechts) unter „Zugriffsschutz“ jederzeit ein Passwort für die Session setzen,
ändern oder wieder entfernen.
Ist ein Passwort gesetzt, verlangt sowohl die Seite als auch die zugehörige
API (Metadaten, Kommentare) eine korrekte Eingabe, bevor Titel oder Inhalte
ausgeliefert werden. Der Admin-Link selbst umgeht den Schutz immer, damit die
Verwaltung nie ausgesperrt wird.

- Passwörter werden mit bcrypt gehasht, nie im Klartext gespeichert.
- Nach erfolgreicher Eingabe merkt sich der Browser einen signierten
  Zugriffs-Token (localStorage) – kein erneutes Eintippen bei jedem Besuch.
- Ändert sich das Passwort, werden alle zuvor ausgestellten Tokens automatisch
  ungültig.
- Eigenes Rate-Limit auf den Login-Versuch (max. 10/Minute/IP) gegen
  Brute-Force, zusätzlich zum allgemeinen Rate-Limit.
- Das Signier-Secret (`APP_SECRET`) wird beim ersten Start automatisch erzeugt
  und in `data/app_secret.key` persistiert (überlebt Container-Neustarts dank
  Volume). Alternativ per Env-Var `APP_SECRET` selbst setzen.

## Übersichtsseite (`/overview`)

Die Startseite listet keine Streams mehr auf – wer alle bestehenden Sessions
sehen will, braucht die separate, per Passwort geschützte Übersichtsseite
unter `/overview`.

- Aktiviert wird sie über die Env-Var `OVERVIEW_PASSWORD`. Ist sie nicht
  gesetzt, ist `/overview` deaktiviert (404).
- Das Passwort ist global (ein Passwort für alle, die die Übersicht sehen
  dürfen) und unabhängig von den optionalen Passwörtern einzelner Sessions.
- Nach erfolgreicher Eingabe merkt sich der Browser einen signierten
  Zugriffs-Token (localStorage), genau wie beim Session-Passwortschutz.
- Die Liste zeigt pro Session Titel, Erstelldatum, Anzahl Playlist-Items und
  die enthaltenen Provider; ein Klick öffnet die jeweilige Session.

```bash
docker run -d \
  --name duett \
  -p 3003:3003 \
  -v duett_data:/app/data \
  -e OVERVIEW_PASSWORD=geheim \
  --restart unless-stopped \
  duett
```

## Sicherheit

- Rate-Limiting: max. 30 schreibende Anfragen/Minute pro IP (Stream/Kommentar
  anlegen, löschen), max. 10 Login-Versuche/Minute pro IP für den
  Passwortschutz.
- Längenlimits für Titel, URL, Name und Kommentartext.
- Ausgaben werden im Frontend escaped (kein HTML-Markup in Kommentaren möglich).
- Kein Login: Wer den Share-Link kennt (und ggf. das Session-Passwort), kann
  kommentieren. Der Admin-Link enthält ein zufälliges 24-stelliges Token und
  sollte nur an vertrauenswürdige Personen weitergegeben werden.

## Projektstruktur

```
Duett/
  server.js            Express + API + SQLite
  spotifyResolver.js    Spotify-Link -> Playlist-Items (serverseitig, ohne API-Key)
  tiktokResolver.js     TikTok-Link -> Playlist-Item (serverseitig, ohne API-Key)
  instagramResolver.js  Instagram-Reel/-Post-Link -> Playlist-Item (serverseitig, ohne API-Key)
  public/
    index.html          Startseite: dreischrittiger Assistent zum Anlegen einer Session
    session.html         Session-Seite: Playlist + Player (ARD/Spotify/YouTube/TikTok/Instagram) + Kommentare
    overview.html        Passwortgeschützte Übersicht aller Sessions (siehe OVERVIEW_PASSWORD)
    app.js
    style.css
  package.json
  Dockerfile
  .dockerignore
  data/app.db          SQLite-Datei (persistent per Docker-Volume)
```

## Lizenz

Copyright (C) 2026 Julian von Bülow

Duett ist freie Software: Sie können es unter den Bedingungen der
[GNU Affero General Public License](LICENSE), wie von der Free Software
Foundation veröffentlicht, weitergeben und/oder modifizieren, entweder gemäß
Version 3 der Lizenz oder (nach Ihrer Wahl) jeder späteren Version
(SPDX: `AGPL-3.0-or-later`).

Wichtig für den Betrieb: Wer eine **veränderte** Version von Duett als
Netzwerkdienst für andere bereitstellt, muss deren Nutzer:innen den
Quellcode dieser Version zugänglich machen (§ 13 AGPL).

Die verwendeten Abhängigkeiten (u. a. Express, better-sqlite3, bcryptjs,
nanoid, hls.js) stehen unter eigenen, mit der AGPL kompatiblen Lizenzen
(MIT, ISC, BSD, Apache-2.0).

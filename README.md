# TC RAIBA Steinach – Redesign 2026

Neuer Entwurf für [tc-steinach.at](https://www.tc-steinach.at/): sportlich, frisch,
für alle Altersklassen. Reines HTML/CSS/JS – keine Programme nötig.

Farben „Sommerhimmel“: Himmelblau `#8CC8EC`, Himmel hell `#E3F1FA`, Abendblau `#1F3B50`,
Tinte `#1C2A36`, Sand `#F3EDE4`, Kreide `#FBF9F5` – dazu Red Court `#E2703F` aus dem
Hero-Foto, nur sparsam für Logo und wichtige Knöpfe.

## Anschauen

`index.html` im Browser öffnen (Doppelklick). Logo, Farben und Schrift:
`logo/index.html`.

## Was ist wo

| Ordner / Datei  | Inhalt |
|-----------------|--------|
| `index.html`    | Die ganze Seite (Start, Aktuelles, Preise, Training, Tenniscafe, Verein, Kontakt) |
| `css/style.css` | Gestaltung – Farben stehen ganz oben unter `:root` |
| `js/main.js`    | Menü fürs Handy, Hero-Foto ausrichten, Einblenden beim Scrollen, Kontaktformular |
| `img/`          | Fotos aus der Galerie der alten Seite, verkleinert – außer dem Aufschlag-Foto im Hero (`aufschlag-sandplatz.jpg`), das Lea mitgebracht hat. Wird das Hero-Foto getauscht, müssen die Maße (Hand, Füße, rechte Kante des Spielers) oben in `js/main.js` angepasst werden |
| `logo/`         | **Verwendet:** das alte Vereinslogo als Kreis (`tc-steinach-logo-alt-kreis.png`, Favicon `favicon.png`, Original `altes-logo-original.jpg`). Daneben die gezeichneten Entwürfe (SVG) als Alternative |
| `werkzeuge/`    | `platzfarbe.swift`: gleicht die Platzfarbe neuer Fotos an das Button-Orange an (siehe unten). `altlogo-kreis.swift`: färbt das alte Logo um und schneidet es als Kreis aus |
| `fonts/`        | Schrift Archivo (SIL Open Font License), lokal statt von Google geladen |

## Herkunft der Inhalte

Alle Fakten (Preise, Trainingszeiten, Mannschaften, Ausschuss,
Öffnungszeiten, Kontakt, Downloads) stammen von der alten Seite (Stand 04.12.2026).
Die PDFs werden weiterhin direkt von tc-steinach.at verlinkt.

Neu formuliert (Vorschläge): Überschrift „Tennis mitten im Wipptal.“, der Text bei „Wer wir
sind“, die Kurztexte auf den Karten und die drei Buchungsschritte.

## Offene Punkte

- **Telefon Tenniscafe** „+43 999373032“ wirkt unvollständig (so auf der alten Seite).
- **Ligen**: Auf der alten Seite standen Zahlen hinter den Ligen (z. B. „BL2 3“)
  und Ränge ohne klare Zuordnung – hier weggelassen.
- **Kindertraining**: Keine Zeiten oder Trainer auf der alten Seite.
  (Die fünf Trainingszeiten auf der Seite sind das Mannschaftstraining – so steht es
  auf der alten Seite unter „Mannschaften“.)
- **Neues aus dem Club** nutzt Grafiken statt Fotos: ein himmelblauer Tennisplatz, der
  sich über alle drei Karten zieht, darauf je ein Motiv mit orangem Logo-Ball. Die Fotos `tenniscafe-aussen.jpg`
  und `jubilaeum-2024.jpg` liegen noch in `img/`, falls Fotos doch besser passen.
- **Kontaktformular** öffnet nur das E-Mail-Programm; ein echtes Formular braucht
  einen Server oder Dienst.
- **Datenschutzerklärung** fehlt (nur die Einverständniserklärung als PDF),
  Impressum ist ein PDF.
- **Social Media**: Die alten Facebook/Twitter-Symbole führten nur auf facebook.com
  bzw. twitter.com – weggelassen. Gibt es einen Vereins-Account?
- **Hero-Foto**: Vor der Veröffentlichung klären, ob der Club das Aufschlag-Foto
  verwenden darf (Bildrechte, ggf. Fotograf:in nennen).

## Neue Fotos: Platzfarbe angleichen

Die Platzfarbe auf den Fotos ist an das Orange der Knöpfe (`#E2703F`) angeglichen –
nur die Platzfläche, Haut, Rasen, Himmel und Trikots bleiben. Für ein neues Foto (am Mac):

```bash
swiftc -O werkzeuge/platzfarbe.swift -o /tmp/platzfarbe
/tmp/platzfarbe apply img/neu.jpg img/neu.jpg 18.6 0.74 0.57 0.9 0.6 0.5 0.6
```

## Altes Logo als Kreis

Die Seite zeigt das alte Vereinslogo, rund ausgeschnitten: Orange → Red Court `#E2703F`,
Schwarz (Hintergrund und Schläger) → Tinte `#1C2A36`, Weiß und der gelbe Ball bleiben.
Neu erzeugen, z. B. in einer anderen Größe (am Mac, im Projektordner):

```
swiftc -O werkzeuge/altlogo-kreis.swift -o /tmp/altlogo-kreis
/tmp/altlogo-kreis logo/altes-logo-original.jpg img/logo-kreis.png 192 208 192 228
```

Die Zahlen am Ende: Bildgröße in Pixeln, Kreismitte (x, y) und Radius im Originalbild.
Das Original ist nur 378 × 435 Pixel groß – für Druck oder Banner besser die Originaldatei
des Logos beim Verein anfragen.

## Vorschau auf GitHub Pages

Zum Anschauen am Handy liegt der Entwurf auf GitHub Pages. Damit er nicht in Google
auftaucht und nicht mit der echten Vereinsseite verwechselt wird, steht in `index.html` und
`logo/index.html` `<meta name="robots" content="noindex, nofollow">`. **Vor dem echten
Start wieder entfernen.**

Handys merken sich Stil und Skript bis zu 10 Minuten. Damit eine neue Version sicher
ankommt, hängt in `index.html` eine Versionsnummer an `css/style.css?v=…` und
`js/main.js?v=…` – bei jeder Änderung an CSS oder JS diese Nummer erhöhen.

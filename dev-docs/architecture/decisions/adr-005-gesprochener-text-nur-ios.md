# ADR-005: Gesprochener Text in der Suche nur auf iOS, mit weichem Rueckfall

## Status

Akzeptiert

## Kontext

Die Bibliothekssuche soll eine Meditation auch ueber das finden, was in ihr gesprochen wird
(ios-067). Dazu muss die App den gesprochenen Text einmal je Meditation erkennen.

Drei Dinge stehen dem entgegen:

1. **Privatsphaere ist nicht verhandelbar.** Audio darf das Geraet nie verlassen, also kommt nur
   eine Erkennung auf dem Geraet in Frage.
2. **Eine solche Erkennung gibt es nur auf einem Teil der Geraete.** Auf iOS bringt das System
   sie ab iOS 26 auf unterstuetzter Hardware mit. Auf Android und auf aelteren iPhones gibt es
   nichts Vergleichbares ohne eigenes Sprachmodell in der App.
3. **Die Regel "beide Plattformen verhalten sich identisch"** (Root-`CLAUDE.md`) wuerde das
   Feature damit ganz verhindern.

Dazu kommt der Standardfall der App: Meditation starten, Telefon weglegen. Nichts darf eine
laufende Meditation hoerbar stoeren.

## Entscheidung

### 1. Bewusste Abweichung: nur iOS

Der gesprochene Text ist eine Verbesserung nur dort, wo das Geraet sie kann. Android und aeltere
iPhones behalten die bisherige Suche unveraendert. Die Regel der vier Raenge ueber Titel und
Lehrer bleibt der gemeinsame Kern beider Plattformen; iOS haengt zwei Raenge fuer den
gesprochenen Text darunter (siehe `LibrarySearchEngine` im Glossar).

Leitsatz: Die Suche wird besser, wo das Geraet es kann, und ist nirgends schlechter als heute.
Kein Schalter, kein Fortschritt, kein Hinweis auf fehlende Unterstuetzung.

### 2. Weicher Rueckfall

- **Verfuegbarkeit wird zur Laufzeit erfragt, nie gespeichert.** `MeditationTranscriptProvider`
  fragt vor jedem Auftrag ueber `TranscriptionServiceProtocol`, welche Sprachen das Geraet gerade
  erkennen kann. Die Antwort "nie" heisst: es wird nichts begonnen.
- **Genau ein Schalter.** `AppDependencies.live()` waehlt einmal zwischen
  `SpeechAnalyzerTranscriptionService` und `UnavailableTranscriptionService`. Das ist die einzige
  Pruefung der iOS-Version fuer dieses Feature. Suche, ViewModel, Ansicht und Debug-Bildschirm
  kennen nur die Protokolle und wissen nicht, ob erkannt werden kann.
- **Gespeicherter Text ueberlebt den Verlust der Erkennung.** Ein einmal erkannter Text bleibt
  durchsuchbar, auch wenn das Geraet spaeter nicht mehr erkennen kann (anderes Geraet nach
  Wiederherstellung, entferntes Sprachmodell).

### 3. Erkannte Texte liegen im Backup

Der Text ist zwar abgeleitet, auf einem aelteren Geraet aber nicht neu erzeugbar. Er liegt
deshalb im gesicherten Bereich der App (`TranscriptFiles`), getrennt von den Bibliotheksdaten,
eine Datei je Meditation. So nimmt, wer auf ein Geraet ohne Erkennung wiederherstellt, seine
Texte mit. Geloescht wird ein Text nur ausdruecklich, zusammen mit seiner Meditation — nie, weil
eine Meditation in der gelesenen Bibliothek fehlt.

### 4. Bei offener App oder waehrend einer Meditation

Erkannt wird, solange die App im Vordergrund ist, egal ob etwas spielt, oder solange ein Timer
oder eine gefuehrte Meditation die Audio-Session haelt, auch bei gesperrtem Bildschirm: die
Hintergrund-Wiedergabe haelt die App dann am Laufen. Nie im Stromsparmodus und nie bei warmem
Geraet (`DeviceConditions.allowsTranscription`). Geht die App ohne laufende Meditation in den
Hintergrund, bricht der laufende Auftrag ab und faengt spaeter von vorn an; ein Abbruch zaehlt nie
als Fehlversuch.

Vordergrund heisst nicht "aktiv": Kontrollzentrum, Mitteilungen oder ein Hinweis des Systems machen
die App kurz inaktiv, sie laeuft aber weiter, und ein Auftrag soll deswegen nicht von vorn
beginnen.

Eine pausierte gefuehrte Meditation behaelt ihre Audio-Session. Im Vordergrund aendert das nichts.
Im Hintergrund spielt dann aber nichts mehr, und das System kann die App anhalten; der Auftrag
steht still und geht spaeter weiter oder beginnt von vorn.

Die Bibliothek liest der Provider immer selbst aus dem gespeicherten Bestand, eine Quelle statt
hereingereichter Listen. Das Nachholen stoesst die App einmal beim Start an, unabhaengig davon,
welcher Tab sich oeffnet: die App startet im zuletzt gewaehlten, und wer vor allem den Timer
nutzt, oeffnet die Bibliothek womoeglich nie. Nach jeder gespeicherten Aenderung (Import,
Bearbeiten) stoesst die Bibliothek es erneut an. Grenze: wartet eine alte Bibliothek noch auf
ihre Umstellung auf lokale Dateien, liest der Provider sie nicht, denn die Umstellung zeigt der
Bibliothek-Tab an; nachgeholt wird dann erst, nachdem die Bibliothek einmal geoeffnet wurde.

Urspruenglich ruhte die Erkennung waehrend jeder Meditation. Am Geraet zeigte sich, dass die App
selten offen ist, ohne dass etwas spielt; lange Aufnahmen kamen so nie durch. Der Standardfall
(Meditation starten, Telefon weglegen) ist deshalb genau die Zeit, in der erkannt wird. Die
Erkennung laeuft mit niedriger Prioritaet; ob Ton und Gongs dabei ungestoert bleiben, prueft der
manuelle Test am Geraet.

### 5. Sprachmodell wird still nachgeladen

Fehlt das Sprachmodell, laedt der Adapter es ueber das System von Apple nach, ohne Rueckfrage und
ohne Anzeige. Das ist der einzige Netzwerkzugriff des Features und uebertraegt weder Audio noch
Text. Gelingt das Laden nicht, ist das "nicht jetzt" und kein Fehlversuch.

### 6. Antesten zaehlt ab dem ersten gesprochenen Wort

Die Sprache wird auf wenigen Minuten angetestet. Diese Minuten zaehlen ab dem Beginn des ersten
erkannten Sprechens, nicht ab dem Anfang der Datei (`TranscriptionTimeLimit`). Viele Meditationen
beginnen mit Musik oder Stille; zaehlte die Grenze ab dem Dateianfang, bliebe das Antesten bei
einem langen Vorspann in beiden Sprachen leer, und die Sprache der App gewaenne fuer immer, auch
wenn sie falsch ist.

Folge: ein Antesten ohne ein einziges Wort hat die ganze Datei gesehen. Die Meditation gilt dann
als erkannt, mit leerem Text, und wird nicht noch zweimal durchlaufen.

### 7. Unterbrochenes stellt sich hinten an

Ein abgebrochener Auftrag faengt von vorn an. Kaeme dieselbe Meditation danach sofort wieder
dran, hielte eine einzige lange Aufnahme, die nie am Stueck durchlaeuft, den ganzen Bestand auf.
Eine in dieser Sitzung unterbrochene Meditation kommt deshalb erst wieder an die Reihe, wenn
sonst nichts offen ist; unter mehreren unterbrochenen die, deren Unterbrechung am laengsten
zurueckliegt (`TranscriptionPlan`). Ein Abbruch bleibt kein Fehlversuch.

### 8. Nicht ladbares Sprachmodell heisst "spaeter", nie die falsche Sprache

Kann das Geraet beide Sprachen, eine davon aber erst nach dem Laden ihres Modells, wird nicht
ersatzweise nur in der vorhandenen Sprache erkannt: ein Text in der falschen Sprache waere
schlechter als ein spaeterer. Der Auftrag ist "nicht jetzt" und zaehlt nicht als Fehlversuch.

Damit das keine Arbeit kostet, wird die Sprache mit fehlendem Modell zuerst angetestet
(`TranscriptLanguageChoice`). Laesst sich das Modell nicht laden, zeigt sich das, bevor die
vorhandene Sprache umsonst angetestet wurde. Was gespeichert wird und welche Sprache bei
Gleichstand gewinnt, haengt nicht von dieser Reihenfolge ab.

## Konsequenzen

### Positiv

- **Privatsphaere bleibt gewahrt**: Audio und Text verlassen das Geraet nie
- **Kein Risiko fuer alte Geraete**: ohne Erkennung laeuft exakt der bisherige Code-Pfad
- **Testbar ohne Geraet**: alle Entscheidungen liegen in Domain und Provider und sind mit einer
  gesteuerten Erkennung belegt; der Adapter ist duenn
- **Nachholen im Standardfall**: erkannt wird gerade dann, wenn das Telefon waehrend einer
  Meditation weggelegt liegt

### Negativ

- **Plattformen laufen auseinander**: dieselbe Suche findet auf einem neuen iPhone mehr als auf
  Android oder einem alten iPhone
- **Der echte Adapter ist nicht automatisch getestet**: Spracherkennung laeuft weder im Simulator
  noch in CI
- **Rechenlast waehrend der Meditation**: die Erkennung laeuft neben Ton und Gongs und kostet
  Akku; Schutz bieten nur Stromsparmodus und Waermezustand

### Mitigationen

- Glossar vermerkt die Abweichung bei `LibrarySearchEngine` und beim gesprochenen Text
- Manueller Test am Geraet ueber den Debug-Bildschirm `DebugTranscriptsView` (Schritte im Ticket ios-067)
- Der zuletzt hinzugefuegte Import wird zuerst erkannt (`TranscriptionPlan`), damit Neues nicht
  hinter dem Bestand wartet

## Wann neu entscheiden

- **Android bekommt eine vergleichbare Erkennung auf dem Geraet.** Dann wandern die zwei
  zusaetzlichen Raenge und der Ausschnitt in den gemeinsamen Kern.
- **Ein Lasttest am Geraet zeigt, dass Erkennen waehrend der Wiedergabe den Ton nicht stoert.**
  Dann kann die Sperre "nie waehrend einer Meditation" fallen, und das Nachholen wird deutlich
  schneller.

## Alternativen (verworfen)

### Eigenes Sprachmodell in der App (beide Plattformen)

**Verworfen weil:** Hunderte Megabyte App-Groesse oder ein eigener Download, deutlich mehr
Rechenlast und Pflegeaufwand — fuer eine Verbesserung der Suche unverhaeltnismaessig.

### Erkennung auf einem Server

**Verworfen weil:** Audio verliesse das Geraet. Widerspricht dem Kernwert der App.

### Feature erst bauen, wenn beide Plattformen es koennen

**Verworfen weil:** Die Bibliothek ist das Kernfeature, und der Rueckfall kostet die uebrigen
Geraete nichts.

### Text als Cache ausserhalb des Backups

**Verworfen weil:** Nach dem Wiederherstellen auf ein Geraet ohne Erkennung waere der Text
unwiederbringlich weg.

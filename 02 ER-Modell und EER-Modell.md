[← Inhaltsverzeichnis](README.md)

# 2 ER-Modell und EER-Modell

Ausgangspunkt sind die sechs Tabellen der 3NF aus [Kapitel 1](01%20Normalisierung%20von%20Verkaufsdaten.md). Aus ihnen leiten wir Entitätstypen, Beziehungen und Kardinalitäten ab, zeichnen ein ER-Modell und ein EER-Modell in Chen-Notation und leiten daraus wieder das relationale Tabellenschema ab, das in [Kapitel 5](05%20Tabellen%20erstellen.md) als SQL umgesetzt wird.

**Leseregel für die (min,max)-Angaben:** Das Paar an einer Entität sagt, wie viele Objekte dieser Entität zu einem Objekt am anderen Ende der Beziehung gehören (Look-across-Schreibweise). Beispiel: Bei Kunde (1,1) und Verkauf (0,n) gehört ein Verkauf zu genau einem Kunden, und ein Kunde hat keinen, einen oder viele Verkäufe.

## A2.1 Entitäten, Attribute und Schlüssel ableiten

**Aufgabe:** Aus der 3NF Entitätstypen und Attribute ableiten, natürliche und künstliche Schlüssel kennzeichnen und jedes Attribut genau einem Entitätstyp oder Beziehungstyp zuordnen.

**Lösung:** Aus jeder Tabelle der 3NF wird ein Entitätstyp mit fachlichem Namen im Singular. Die Beziehungen kommen erst in A2.2 dazu, deshalb tauchen Fremdschlüssel hier noch nicht als Attribute auf: `customer_id` und `salesperson_id` in `Verkauf`, `article_id` in `Position` und `manufacturer_id` in `Artikel` entstehen im Modell später aus den Beziehungen. Auch `sale_id` in `Position` gehört dazu, die Verkaufsposition wird über ihren Verkauf identifiziert (schwache Entität, siehe A2.4). Ins Modell gehört von dieser Tabelle nur `position_no` als eigenes Attribut.

Entitätenliste mit Attributen und Schlüsseln (unterstrichen = Schlüsselattribut):

| Entitätstyp | Attribute | Schlüssel | Art |
| --- | --- | --- | --- |
| Kunde | <u>Kunden_ID</u>, Vorname, Nachname, Geburtsdatum, Straße und Hausnummer, PLZ, Ort, Kundenland | Kunden_ID | künstlich |
| Verkäufer | <u>Verkäufer_ID</u>, Vorname, Nachname, Vertriebsland | Verkäufer_ID | künstlich |
| Hersteller | <u>Hersteller_ID</u>, Herstellername, Herstellerland | Hersteller_ID | künstlich |
| Artikel | <u>Artikel_ID</u>, Artikelbezeichnung, Einzelpreis | Artikel_ID | künstlich |
| Verkauf | <u>Verkaufs_ID</u>, Gesamtbetrag | Verkaufs_ID | künstlich |
| Verkaufsposition | Positionsnummer, Menge | Positionsnummer ist nur zusammen mit dem Verkauf eindeutig (partieller Schlüssel) | künstlich, teilweise vom Verkauf geliehen |

Die Attribute heißen hier fachlich (deutsch). Die englischen Spaltennamen der 3NF (`surname`, `unit_price` usw.) kommen erst im Tabellenschema in A2.5 wieder.

**Lösungsweg, Begründung der Schlüssel:** Alle Schlüssel sind künstlich. Einen natürlichen Schlüssel aus den Daten gibt es nirgends:

- `Kunden_ID`: Name und Geburtsdatum könnten zufällig bei zwei Kunden gleich sein, und die Anschrift ändert sich. Fachlich eindeutig ist ein Kunde deshalb erst durch die vergebene ID, jede ID steht für genau einen Kunden.
- `Verkäufer_ID`: Gleiches Problem. Im Datensatz kommen sogar zwei Verkäufer mit dem Vornamen Sabine vor (Hellberg und Kaufhold), ein Name allein reicht also nicht.
- `Hersteller_ID`: Der Herstellername wäre noch am ehesten als natürlicher Schlüssel denkbar. Ein Name kann sich aber ändern (Umbenennung, Übernahme), eine ID bleibt stabil. Außerdem ist ein kurzer Zahlenschlüssel als Verweis einfacher.
- `Artikel_ID`: Die Bezeichnung ist nicht eindeutig. "Maus" kann verschiedene Modelle meinen, und mehrere Hersteller bieten dieselbe Artikelart an.
- `Verkaufs_ID`: Der Verkauf hat in den Rohdaten gar kein Merkmal, das ihn eindeutig macht, ein Datum fehlt zum Beispiel ganz. Deshalb vergeben wir eine laufende Nummer.
- `Positionsnummer`: Sie zählt die Positionen innerhalb eines Verkaufs hoch (1, 2, ...). Eindeutig ist sie nur zusammen mit der `Verkaufs_ID`: Verkauf 6 und Verkauf 9 haben jeweils eine Position 1. Das ist der zusammengesetzte Schlüssel aus der 1NF.

**Zuordnung der Attribute:** Alle Attribute der 3NF sind einem Entitätstyp zugeordnet. Kein Attribut gehört zu einem Beziehungstyp: Die Menge hängt an der Verkaufsposition (eine Zeile des Verkaufs), nicht an der Verbindung zwischen Verkauf und Artikel, weil die Position eine eigene Entität ist. Daher bleiben die Beziehungstypen in A2.2 ohne eigene Attribute.

**Ergebnis:** Sechs Entitätstypen mit insgesamt 22 Attributen (Kunde 8, Verkäufer 4, Hersteller 3, Artikel 3, Verkauf 2, Verkaufsposition 2). Die 3NF-Attribute ohne IDs und Fremdschlüssel sind Kunde 7, Verkäufer 3, Hersteller 2, Artikel 2, Verkauf 1 (`total_price`) und Position 1 (`qty`), dazu `position_no`. Jedes davon kommt in der Liste genau einmal vor. Verglichen mit einer Beispiellösung aus dem Nachschlagewerk bleiben wir bewusst bei unserer 3NF: Der Gesamtbetrag bleibt am Verkauf, und die Position wird über Verkauf und Positionsnummer identifiziert statt über eine eigene Positions_ID.

## A2.2 Beziehungen und Kardinalitäten bestimmen

**Aufgabe:** Jede Beziehung als Satz in beide Richtungen formulieren, als 1:1, 1:n oder m:n mit (min,max) angeben und begründen, ob eine Zuordnung verpflichtend (mindestens 1) oder optional (0) ist.

**Lösung, Beziehungsliste:** Jede Beziehung bekommt einen Verb-Namen, damit man sie in der Raute lesen kann.

| Beziehung | Typ | Min-Max je Entität |
| --- | --- | --- |
| Kunde **tätigt** Verkauf | 1:n | Kunde (1,1), Verkauf (0,n) |
| Verkäufer **betreut** Verkauf | 1:n | Verkäufer (1,1), Verkauf (0,n) |
| Verkauf **enthält** Verkaufsposition | 1:n, identifizierend | Verkauf (1,1), Verkaufsposition (1,n) |
| Verkaufsposition **bezieht sich auf** Artikel | n:1 | Verkaufsposition (0,n), Artikel (1,1) |
| Hersteller **stellt her** Artikel | 1:n | Hersteller (1,1), Artikel (0,n) |

Alle fünf Beziehungen sind 1:n. Eine 1:1-Beziehung gibt es nicht, weil auf einer Seite immer mehrere Objekte vorkommen können. Die Beziehungstypen haben keine eigenen Attribute, das stand schon in A2.1.

**Lösungsweg, Sätze in beide Richtungen und Begründung der Minima:**

1. **Kunde und Verkauf** (`tätigt`)
   - Ein Kunde tätigt keinen, einen oder mehrere Verkäufe: (0,n). Der Minimalwert 0 ist erlaubt, denn ein Kunde darf angelegt sein, ohne schon etwas gekauft zu haben (Einfügeanomalie aus A1.5: Stammdaten ohne Vorgang müssen möglich sein). Im Datensatz hat jeder der 9 Kunden genau einen Verkauf, das ist aber nur eine Momentaufnahme.
   - Ein Verkauf wird von genau einem Kunden getätigt: (1,1). Ein Verkauf ohne Kunde wäre fachlich nicht sinnvoll, und zwei Kunden pro Verkauf kennen die Daten nicht (`customer_id` in `Verkauf`). Das ist die Teilnahmebedingung "total".
2. **Verkäufer und Verkauf** (`betreut`)
   - Ein Verkäufer betreut keinen, einen oder viele Verkäufe: (0,n). Alwin Sommer betreut zum Beispiel die Verkäufe 4 und 5, ein neu eingestellter Verkäufer darf noch keinen haben.
   - Ein Verkauf wird von genau einem Verkäufer betreut: (1,1), wie bei `salesperson_id` in `Verkauf`.
3. **Verkauf und Verkaufsposition** (`enthält`)
   - Ein Verkauf enthält mindestens eine und beliebig viele Positionen: (1,n). Ein Verkauf ohne Position wäre leer und hätte keinen Gesamtbetrag, Verkauf 6 hat zwei Positionen, Verkauf 3 genau eine.
   - Eine Position gehört zu genau einem Verkauf: (1,1). Das ist die Existenzabhängigkeit der schwachen Entität, die Position gibt es nicht ohne ihren Verkauf. Daher wird sie in A2.4 zur identifizierenden Beziehung.
4. **Verkaufsposition und Artikel** (`bezieht sich auf`)
   - Eine Position bezieht sich auf genau einen Artikel: (1,1) am Artikel. Eine Position ist "ein Artikel in einer Menge", ohne Artikel hätte sie keinen Sinn.
   - Ein Artikel kann in keiner, einer oder vielen Positionen vorkommen: (0,n) an der Position. Die Maus steht in den Verkäufen 2, 4 und 9, die Festplatte nur in 6, und ein neuer Artikel im Sortiment hat noch gar keine Position (Webcam-Beispiel aus A1.5).
5. **Hersteller und Artikel** (`stellt her`)
   - Ein Hersteller stellt keinen, einen oder viele Artikel her: (0,n). Logitech stellt Tastatur und Maus her. Die 0 ist unsere Entscheidung: Ein Hersteller darf angelegt sein, bevor sein erster Artikel im Sortiment ist.
   - Ein Artikel hat genau einen Hersteller: (1,1), wie bei `manufacturer_id` in `Artikel`. Ein Artikel ohne Hersteller kommt in den Daten nicht vor.

**Prüfung auf m:n:** Zwischen Kunde und Artikel gilt fachlich: Ein Kunde kauft viele Artikel, und ein Artikel wird von vielen Kunden gekauft. Das ist eine indirekte m:n-Beziehung, die über `Verkauf` und `Verkaufsposition` läuft. Wir zeichnen sie nicht extra ein, denn die Verkaufsposition ist bereits als eigene Entität da und löst sie auf. Sie trägt zusätzlich die Menge, die zur Verbindung gehört und nicht zu Kunde oder Artikel allein. Würde man Kunde und Artikel zusätzlich direkt verbinden, hätte man dieselbe Information doppelt und müsste sie bei jedem Verkauf an zwei Stellen pflegen. Damit gibt es in unserem Modell keine direkte m:n-Beziehung, die aufgelöst werden müsste.

**Ergebnis:** Fünf Beziehungen mit Typ, (min,max) und Begründung, jede in beide Richtungen lesbar. Zur Probe: Kunde 6 (Fenna Huisman) hat Verkauf 6 mit zwei Positionen (Festplatte, Tastatur). Das passt zu (1,1) am Kunden bei `tätigt` und zu (1,n) bei `enthält`. Die Tastatur steht außerdem in den Verkäufen 1 und 9, also (0,n) bei `bezieht sich auf`.

## A2.3 ER-Modell in Chen-Notation zeichnen

**Aufgabe:** Entitätstypen, Beziehungstypen, Attribute, Schlüssel und Kardinalitäten in Chen-Notation zeichnen (ohne Tabellenkästen und Krähenfüße) und das Modell an zwei konkreten Verkaufsfällen prüfen.

**Lösung:**

![ER-Modell in Chen-Notation](bilder/er-modell.png)

**Lösungsweg, Aufbau und Darstellungsentscheidungen:**

- Entitätstypen sind Rechtecke, Beziehungstypen Rauten, Attribute Ellipsen. Schlüsselattribute sind unterstrichen. Die Beziehungen laufen nur über Raute und Linie.
- Die Entitäten und Attribute stammen 1:1 aus der Liste in A2.1, die Beziehungen und ihre (min,max)-Angaben aus A2.2. Jedes Attribut kommt genau einmal vor.
- Die Kardinalitäten stehen in der Min-Max-Schreibweise an der Linie der jeweiligen Entität. Die Leseregel steht in der Legende im Bild.
- **Verkaufsposition** ist im ER-Modell noch ein normales Rechteck. Ihr Schlüssel ist (`Verkaufs_ID`, `Positionsnummer`). Gezeichnet ist nur die Ellipse `Positionsnummer` unterstrichen, weil `Verkaufs_ID` kein Attribut der Position ist, sondern über die Beziehung `enthält` vom Verkauf kommt (A2.1). Eine künstliche Positions-ID brauchen wir dafür nicht. Das passt zu unserer 3NF aus Kapitel 1 und lässt sich in A2.4 ohne Umbau um die schwache Entität erweitern.
- Fremdschlüssel (`customer_id`, `article_id` usw.) tauchen nicht als Attribute auf, sie entstehen erst im Tabellenmodell aus den Rauten (A2.5).

**Prüfsatz 1: Verkauf 6.** Kunde 6 (Fenna Huisman) hat bei Verkäuferin Sabine Kaufhold (Verkäufer 4) zwei Positionen gekauft.

| Weg im Modell | Konkrete Daten | passt zu |
| --- | --- | --- |
| Kunde `tätigt` Verkauf | Kunde 6 tätigt Verkauf 6 | (1,1) am Kunden, (0,n) am Verkauf |
| Verkäufer `betreut` Verkauf | Verkäufer 4 betreut Verkauf 6 | (1,1) am Verkäufer, (0,n) am Verkauf |
| Verkauf `enthält` Verkaufsposition | Verkauf 6 enthält (6, 1) und (6, 2) | (1,n), also mindestens eine Position |
| Position `bezieht sich auf` Artikel | (6, 1) auf Festplatte (Menge 2), (6, 2) auf Tastatur (Menge 1) | (1,1) am Artikel, genau ein Artikel je Position |
| Hersteller `stellt her` Artikel | Maxtor stellt die Festplatte her, Logitech die Tastatur | (1,1) am Hersteller, genau ein Hersteller je Artikel |

Der Gesamtbetrag 820,00 am Verkauf entspricht 2 mal 400 plus 1 mal 20. Das Modell kann den Fall also ohne Widerspruch abbilden: ein Verkauf mit zwei Positionen, zwei verschiedenen Artikeln und zwei Herstellern.

**Prüfsatz 2: Verkauf 3.** Kunde 3 (Albert Wojack) kauft bei Lars Kramer (Verkäufer 1) einen Drucker.

| Weg im Modell | Konkrete Daten | passt zu |
| --- | --- | --- |
| Kunde `tätigt` Verkauf | Kunde 3 tätigt Verkauf 3 | (1,1) und (0,n) |
| Verkäufer `betreut` Verkauf | Verkäufer 1 betreut Verkauf 3, aber auch Verkauf 1 | (0,n), ein Verkäufer mit mehreren Verkäufen |
| Verkauf `enthält` Verkaufsposition | genau eine Position (3, 1) | (1,n) mit n = 1, das Minimum ist erfüllt |
| Position `bezieht sich auf` Artikel | (3, 1) auf Drucker, Menge 1 | (1,1) am Artikel |
| Hersteller `stellt her` Artikel | Hewlett Packard stellt den Drucker her | (1,1) am Hersteller |

Gesamtbetrag 300,00 gleich 1 mal 300. Der Verkäufer Kramer ist hier der Beleg dafür, dass derselbe Verkäufer mehrere Verkäufe haben darf (0,n bei `betreut`).

**Ergebnis:** Alle sechs Tabellen der 3NF sind als Entitätstypen vorhanden (Kunde, Verkäufer, Hersteller, Artikel, Verkauf, Verkaufsposition), und alle Attribute der 3NF außer den Fremdschlüsseln stehen im Bild. Die Abbildung hat 22 Attribut-Ellipsen, genau die Zahl aus A2.1: Kunde 8, Verkäufer 4, Hersteller 3, Artikel 3, Verkauf 2 und Verkaufsposition 2.

## A2.4 EER-Modell erstellen und erläutern

**Aufgabe:** Aus dem ER-Modell eine EER-Fassung erstellen, in der die Verkaufsposition als schwache Entität über ihren Verkauf und ihre Positionsnummer identifiziert wird (identifizierende Beziehung, partieller Schlüssel, verpflichtende Zuordnung), die Identifikation erläutern, die Annahme zur Positionsnummer festhalten und das Modell an zwei Positionen prüfen.

**Lösung:**

![EER-Modell in Chen-Notation](bilder/eer-modell.png)

Alle anderen Entitäten, Beziehungen und Kardinalitäten bleiben gegenüber A2.3 unverändert. Geändert ist nur die Darstellung der Verkaufsposition und der Beziehung `enthält`:

| Baustein | ER-Modell (A2.3) | EER-Modell (A2.4) |
| --- | --- | --- |
| Verkaufsposition | einfaches Rechteck | doppeltes Rechteck, also schwache Entität |
| Beziehung `enthält` | einfache Raute | doppelte Raute, die identifizierende Beziehung |
| Linie Raute zu Verkaufsposition | einfach | doppelt, jede Position muss zu einem Verkauf gehören (totale Teilnahmebedingung) |
| `Positionsnummer` | durchgezogen unterstrichen | gestrichelt unterstrichen, also partieller Schlüssel |

Das EER-Modell bleibt dabei ein fachliches Modell, es ist kein Tabellenmodell.

**Lösungsweg, Erläuterung der Identifikation und Zuordnung:**

- Die Verkaufsposition hat keinen vollständigen eigenen Schlüssel. Die `Positionsnummer` zählt die Zeilen eines Verkaufs hoch (1, 2, ...) und ist damit nur innerhalb eines Verkaufs eindeutig. Sie ist der **partielle Schlüssel**.
- Eindeutig wird die Position durch die Kombination aus dem Schlüssel des besitzenden Verkaufs (`Verkaufs_ID`) und der `Positionsnummer`. Die `Verkaufs_ID` ist dabei kein eigenes Attribut der Position, sondern kommt über die identifizierende Beziehung `enthält` zur Position.
- Zuordnung: Jede Position gehört zu **genau einem** Verkauf (Angabe (1,1) am Verkauf, doppelte Linie zur Position), ein Verkauf hat **mindestens eine** Position (1,n). Eine Position ohne Verkauf kann es nicht geben, löscht man den Verkauf, ist fachlich auch die Position weg (Existenzabhängigkeit).
- Die Beziehung `bezieht sich auf` zum Artikel ist eine normale Beziehung (einfache Raute): Der Artikel gehört nicht zur Identifikation der Position. Zwei Positionen im selben Verkauf mit demselben Artikel wären nach dem Modell möglich, werden durch die Positionsnummer aber unterscheidbar.

**Modellannahme:** Die Positionsnummer wird innerhalb eines Verkaufs nur einmal vergeben. Ohne diese Annahme wäre (`Verkaufs_ID`, `Positionsnummer`) nicht eindeutig und der partielle Schlüssel würde nicht funktionieren. Die Annahme muss später im Tabellenmodell durch den zusammengesetzten Primärschlüssel erzwungen werden (A2.5).

**Prüfung an zwei Verkaufspositionen:**

| Position | Verkauf (besitzende Entität) | Positionsnummer | Inhalt | Eindeutig durch |
| --- | --- | --- | --- | --- |
| Beispiel 1 | Verkauf 6 | 1 | Festplatte, Menge 2 | (6, 1) |
| Beispiel 2 | Verkauf 9 | 1 | Maus, Menge 2 | (9, 1) |

Beide Positionen haben die Positionsnummer 1. Allein wäre die Nummer also doppelt vergeben, ein einzelner Schlüssel würde nicht reichen. Erst zusammen mit dem Verkauf sind (6, 1) und (9, 1) zwei unterscheidbare Positionen. Ebenso unterscheiden sich (6, 1) und (6, 2) (Festplatte und Tastatur) innerhalb von Verkauf 6 durch die Positionsnummer.

**Begründung der Modellierung als schwache Entität:** Die Position hat in unseren Daten keinen natürlichen Schlüssel. Man könnte eine eigene `Positions_ID` einführen. Wir verzichten bewusst darauf: Die Position wird über ihren Verkauf identifiziert, das ist fachlich ehrlich, weil sie nur als Zeile eines Verkaufs Sinn hat, und es spart eine zusätzliche Spalte, die fachlich nichts aussagt. Der Nachteil ist ein zusammengesetzter Schlüssel, der später in der Tabelle `Position` auch Fremdschlüssel des Verkaufs sein muss.

**Ergebnis:** Das EER-Modell mit der Verkaufsposition als schwacher Entität liegt vor. Jede Verkaufsposition ist über ihren Verkauf und ihre Positionsnummer eindeutig identifizierbar, und Schlüssel, Zuordnung und Modellannahme sind nachvollziehbar dargestellt.

## A2.5 Relationales Modell ableiten und vergleichen

**Aufgabe:** Aus dem EER-Modell Tabellen, Primär- und Fremdschlüssel ableiten, den Attributen Datentypen zuordnen, das Ergebnis mit 3NF, ER- und EER-Modell vergleichen und mindestens drei Übereinstimmungen oder Abweichungen dokumentieren.

**Lösung, Ableitungsregeln:** Zielsystem ist MySQL, die Spaltennamen sind die englischen aus der 3NF. Jeder Entitätstyp wird zu einer Tabelle, jede 1:n-Beziehung zu einem Fremdschlüssel auf der n-Seite, die schwache Entität zu einer Tabelle mit zusammengesetztem Primärschlüssel. Eine m:n-Beziehung gibt es nicht, also braucht es keine zusätzliche Zwischentabelle.

| Beziehung aus dem Modell | Umsetzung im Tabellenmodell |
| --- | --- |
| Kunde `tätigt` Verkauf | `Verkauf.customer_id` als FK auf `Kunde`, `NOT NULL` |
| Verkäufer `betreut` Verkauf | `Verkauf.salesperson_id` als FK auf `Verkaeufer`, `NOT NULL` |
| Verkauf `enthält` Verkaufsposition (identifizierend) | `Position.sale_id` als FK auf `Verkauf`, zugleich Teil des Primärschlüssels |
| Position `bezieht sich auf` Artikel | `Position.article_id` als FK auf `Artikel`, `NOT NULL` |
| Hersteller `stellt her` Artikel | `Artikel.manufacturer_id` als FK auf `Hersteller`, `NOT NULL` |

Dass die Fremdschlüssel `NOT NULL` sind, kommt aus dem Minimum 1 der Teilnahmebedingung: Jeder Verkauf braucht einen Kunden und einen Verkäufer, jede Position einen Artikel, jeder Artikel einen Hersteller.

**Relationales Tabellenschema** (PK = Primärschlüssel, FK = Fremdschlüssel). Es ist identisch mit `sql/01_struktur.sql` und `sql/02_integritaet.sql`:

| Tabelle | Spalte | Datentyp | Schlüssel | Hinweis |
| --- | --- | --- | --- | --- |
| `Kunde` | `customer_id` | INT | PK | `AUTO_INCREMENT` |
| | `surname` | VARCHAR(50) | | `NOT NULL` |
| | `name` | VARCHAR(50) | | `NOT NULL` |
| | `birthdate` | DATE | | `NOT NULL` |
| | `plz` | VARCHAR(10) | | Text, weil PLZ führende Nullen haben können (die 2150 aus Espoo ist vermutlich eine 02150), NULL erlaubt |
| | `city` | VARCHAR(80) | | `NOT NULL` |
| | `street` | VARCHAR(100) | | Straße mit Hausnummer, NULL erlaubt |
| | `country` | VARCHAR(50) | | `NOT NULL` |
| `Verkaeufer` | `salesperson_id` | INT | PK | `AUTO_INCREMENT` |
| | `surname`, `name` | VARCHAR(50) | | `NOT NULL` |
| | `country` | VARCHAR(50) | | `NOT NULL` |
| `Hersteller` | `manufacturer_id` | INT | PK | `AUTO_INCREMENT` |
| | `name` | VARCHAR(100) | | `NOT NULL` |
| | `country` | VARCHAR(50) | | `NOT NULL` |
| `Artikel` | `article_id` | INT | PK | `AUTO_INCREMENT` |
| | `manufacturer_id` | INT | FK auf `Hersteller` | `NOT NULL` |
| | `article` | VARCHAR(100) | | `NOT NULL` |
| | `unit_price` | DECIMAL(10,2) | | `NOT NULL`, Geldbetrag |
| `Verkauf` | `sale_id` | INT | PK | `AUTO_INCREMENT` |
| | `customer_id` | INT | FK auf `Kunde` | `NOT NULL` |
| | `salesperson_id` | INT | FK auf `Verkaeufer` | `NOT NULL` |
| | `total_price` | DECIMAL(10,2) | | `NOT NULL`, Geldbetrag |
| `Position` | `sale_id` | INT | PK (Teil 1), FK auf `Verkauf` | `NOT NULL` |
| | `position_no` | INT | PK (Teil 2) | `NOT NULL`, zählt pro Verkauf ab 1 |
| | `article_id` | INT | FK auf `Artikel` | `NOT NULL` |
| | `qty` | INT | | `NOT NULL`, Menge |

Der Primärschlüssel von `Position` ist (`sale_id`, `position_no`). Das erzwingt die Modellannahme aus A2.4: Dieselbe Kombination kann nicht zweimal vorkommen, `position_no` 1 darf aber in jedem Verkauf einmal auftauchen (bei uns (6, 1) und (9, 1)).

**Vergleichsprotokoll:**

| Nr. | Vergleichspunkt | Ergebnis | Begründung |
| --- | --- | --- | --- |
| 1 | Tabellen gegenüber der 3NF | Übereinstimmung | Es sind weiterhin 6 Tabellen mit denselben Namen und Spalten wie in der 3NF aus [Kapitel 1](01%20Normalisierung%20von%20Verkaufsdaten.md). Neu sind nur Datentypen und `NOT NULL`. |
| 2 | Entitäten gegenüber dem ER-Modell | Übereinstimmung | 6 Entitätstypen sind zu 6 Tabellen geworden, alle 22 Attribute aus dem Modell sind Spalten. |
| 3 | Fremdschlüssel gegenüber dem ER-Modell | Abweichung (Darstellung) | Im ER- und EER-Modell sind `customer_id`, `salesperson_id`, `article_id`, `manufacturer_id` und `Position.sale_id` keine Attribute, sie stecken in den Rauten. Im Tabellenmodell sind es echte Spalten, weil eine Beziehung dort nur über einen Schlüsselverweis existiert. Das ergibt 22 Attribute plus 5 Fremdschlüsselspalten gleich 27 Spalten. |
| 4 | Beziehungstypen | Abweichung (Darstellung) | Die 5 Rauten sind keine Tabellen. Da alles 1:n ist, wird keine Beziehung zur eigenen Tabelle (anders als bei m:n). |
| 5 | Schwache Entität gegenüber dem EER-Modell | Übereinstimmung | `Positionsnummer` als partieller Schlüssel ist `position_no`, die identifizierende Beziehung `enthält` ist der Fremdschlüssel `sale_id`, beides zusammen ist der Primärschlüssel. Die doppelte Raute und die doppelte Linie sind im Tabellenmodell nicht mehr sichtbar, sondern stecken in Primärschlüssel und `NOT NULL`. |
| 6 | Minimum (1,n) bei `enthält` | Abweichung (nicht durch Schlüssel abbildbar) | "Ein Verkauf hat mindestens eine Position" lässt sich mit PK und FK nicht erzwingen, denn `Verkauf` hat keine Spalte, die auf `Position` zeigt. Das müsste die Anwendung oder ein Trigger prüfen. Die (1,1)-Seiten sind dagegen durch `NOT NULL` gelöst. |
| 7 | Gesamtbetrag gegenüber der Beispiellösung | Abweichung (bewusst) | Die Beispiellösung hat keinen `total_price` am Verkauf, wir behalten ihn aus der 3NF. Er ist rechnerisch ableitbar (Summe aus `qty` mal `unit_price`) und muss bei Änderungen mitgepflegt werden, das ist eine bekannte Redundanz. Verkauf 6: 2 mal 400 plus 1 mal 20 gleich 820. |
| 8 | Positionsschlüssel gegenüber der Beispiellösung | Abweichung (bewusst) | Die Beispiellösung nutzt eine eigene `Positions_ID`. Wir identifizieren die Position über (`sale_id`, `position_no`). Das spart eine Spalte, dafür müsste `Position` bei Verweisen darauf zwei Spalten mitführen (aktuell verweist nichts auf `Position`). |

**Ergebnis:** Das Tabellenschema bildet alle Attribute, Schlüssel und Beziehungen aus 3NF, ER- und EER-Modell ab. Die Abweichungen sind entweder reine Darstellungsunterschiede (3, 4), eine Grenze von Schlüsseln (6) oder bewusste Entscheidungen gegenüber der Beispiellösung (7, 8). Gefordert waren mindestens drei Punkte, hier sind es acht. Das Schema wird in [Kapitel 5](05%20Tabellen%20erstellen.md) und [Kapitel 6](06%20Tabellen%20verknüpfen.md) als SQL umgesetzt.

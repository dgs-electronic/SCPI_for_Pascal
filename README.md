# Dokumentation und Handbuch: SCPI via Ethernet für Pascal

Dieses Projekt bietet eine Object-Pascal-Implementierung zur Steuerung von Messgeräten über das SCPI-Protokoll (Standard Commands for Programmable Instruments) via TCP/IP-Ethernet-Verbindungen. Speziell implementiert ist die Unterstützung für das programmierbare Labornetzteil **Siglent SPD3303X**.

## Inhaltsverzeichnis
1. [Übersicht](#übersicht)
2. [Klasse TSCPIviaEthernet (scpiviaethernet.pas)](#klasse-tscpiviaethernet-scpiviaethernetpas)
   - [Methodenreferenz](#methodenreferenz)
3. [Klasse TSiglentSPD3303X (siglentspd3303x.pas)](#klasse-tsiglentspd3303x-siglentspd3303xpas)
   - [Modi und Typen](#modi-und-typen)
   - [Methodenreferenz](#methodenreferenz-1)
4. [Nutzungsbeispiel (socketclient.lpr)](#nutzungsbeispiel-socketclientlpr)
5. [Wichtige Hinweise zur Hardware-Kommunikation](#wichtige-hinweise-zur-hardware-kommunikation)

---

## Übersicht

Die Implementierung ist in zwei Abstraktionsebenen aufgeteilt:
1. **`TSCPIviaEthernet`** (in `scpiviaethernet.pas`): Eine generische Basisklasse für die SCPI-Kommunikation über standardisierte TCP-Sockets.
2. **`TSiglentSPD3303X`** (in `siglentspd3303x.pas`): Eine spezialisierte, von `TSCPIviaEthernet` abgeleitete Klasse, die die SCPI-Befehle des Netzteils Siglent SPD3303X in anwendungsfreundliche Pascal-Funktionen und -Prozeduren kapselt.

---

## Klasse `TSCPIviaEthernet`

Definiert in der Unit `SCPIviaEthernet` (`scpiviaethernet.pas`). Sie kapselt die Low-Level-Socketverbindung unter Verwendung der Unit `Sockets` von Free Pascal.

### Methodenreferenz

#### `constructor Create;`
- **Beschreibung:** Erstellt eine neue Instanz und initialisiert die Standardwerte:
  - Standard-IP: `192.168.178.67`
  - Standard-Port: `5025` (Standardport für SCPI über Roh-TCP)
  - End-of-Line-Zeichen (EOL): Linefeed (`#10`)
  - Initialisiert einen IPv4 TCP-Socket.

#### `destructor Destroy; override;`
- **Beschreibung:** Schließt den Socket und gibt die Ressourcen frei.

#### `procedure SetIP_Adress(ip: string);`
- **Beschreibung:** Setzt die Ziel-IP-Adresse des SCPI-Geräts.

#### `procedure SetIP_Port(port: word);`
- **Beschreibung:** Setzt den TCP-Zielport (Standard ist `5025`).

#### `procedure SetEOLString(str: string);`
- **Beschreibung:** Definiert das Zeilenendezeichen für SCPI-Nachrichten. Einige Geräte verlangen `Linefeed` (`#10`), andere `Carriage Return` + `Linefeed` (`#13#10`) oder gar kein EOL.

#### `procedure Connect;`
- **Beschreibung:** Stellt die TCP-Verbindung zum konfigurierten SCPI-Gerät her.

#### `procedure Disconnect;`
- **Beschreibung:** Trennt die TCP-Verbindung sauber mittels `fpShutdown`.

#### `procedure Send(Message: string);`
- **Beschreibung:** Sendet einen SCPI-Befehl (ergänzt um das konfigurierte EOL-Zeichen) an das Gerät.

#### `procedure SendIDN;`
- **Beschreibung:** Sendet die standardisierte SCPI-Identifikationsanfrage `*IDN?` und speichert die Antwort intern ab.

#### `function Receive: LongInt;`
- **Beschreibung:** Liest anstehende Daten vom Socket in den internen Puffer ein. Gibt die Anzahl der gelesenen Bytes zurück.

#### `function Receive(var Buf: array of char): LongInt;`
- **Beschreibung:** Überladene Empfangsfunktion. Liest Daten direkt in das übergebene Zeichenarray `Buf` ein.

#### `function getInstrumentID: string;`
- **Beschreibung:** Gibt die Identifikationsdaten des Geräts zurück. Falls noch nicht abgerufen, wird intern `SendIDN` aufgerufen.

#### `function getReceiveBuffer: string;`
- **Beschreibung:** Gibt den aktuellen Inhalt des internen Empfangspuffers als Pascal-`string` zurück.

---

## Klasse `TSiglentSPD3303X`

Definiert in der Unit `SiglentSPD3303X` (`siglentspd3303x.pas`). Sie erbt von `TSCPIviaEthernet` und überschreibt das EOL-Verhalten (`SetEOLString('')`), da das SPD3303X keine Zeilenumbruchzeichen am Ende von Befehlen erwartet.

### Modi und Typen

```pascal
type TMode = (INDEPENDANT=0, SERIELL, PARALLEL);
```
Dieser Typ repräsentiert die Betriebsmodi des Netzteils:
- **`INDEPENDANT` (0):** Die Kanäle CH1 und CH2 arbeiten unabhängig voneinander.
- **`SERIELL` (1):** Die Kanäle CH1 und CH2 werden in Reihe geschaltet (Spannungen addieren sich).
- **`PARALLEL` (2):** Die Kanäle CH1 und CH2 werden parallel geschaltet (Ströme addieren sich).

### Methodenreferenz

#### `constructor Create;`
- **Beschreibung:** Ruft den übergeordneten Konstruktor auf und setzt das EOL-Zeichen auf einen leeren String (`''`).

#### `function ConnectedInstrumentIsCompatible: Boolean;`
- **Beschreibung:** Prüft anhand der ID-Abfrage (`getInstrumentID`), ob es sich um ein kompatibles Gerät handelt (enthält `"Siglent"` und `"SPD3303"`).

#### `procedure setVoltage(channel: integer; voltage: real);`
- **Beschreibung:** Setzt die Sollspannung für den angegebenen Kanal (`channel`: `1` oder `2`).
- **SCPI-Befehl:** `CH<kanal>:VOLT <spannung>`

#### `procedure setCurrent(channel: integer; current: real);`
- **Beschreibung:** Setzt den maximalen Strom für den angegebenen Kanal (`channel`: `1` oder `2`).
- **SCPI-Befehl:** `CH<kanal>:CURR <strom>`

#### `function measureVoltage(channel: integer): real;`
- **Beschreibung:** Misst die aktuelle Ausgangsspannung am angegebenen Kanal (`channel`: `1` oder `2`).
- **SCPI-Befehl:** `MEAS VOLT? CH<kanal>`

#### `function measureCurrent(channel: integer): real;`
- **Beschreibung:** Misst den aktuellen Ausgangsstrom am angegebenen Kanal (`channel`: `1` oder `2`).
- **SCPI-Befehl:** `MEAS CURR? CH<kanal>`

#### `function measurePower(channel: integer): real;`
- **Beschreibung:** Misst die aktuelle Ausgangsleistung am angegebenen Kanal (`channel`: `1` oder `2`).
- **SCPI-Befehl:** `MEAS POWE? CH<kanal>`

#### `procedure enableOutput(channel: integer);`
- **Beschreibung:** Schaltet den Ausgang des Kanals ein (`channel`: `1`, `2` oder `3`).
- **SCPI-Befehl:** `OUTP CH<kanal>,ON`

#### `procedure disableOutput(channel: integer);`
- **Beschreibung:** Schaltet den Ausgang des Kanals aus (`channel`: `1`, `2` oder `3`).
- **SCPI-Befehl:** `OUTP CH<kanal>,OFF`

#### `procedure setMode(mode: TMode);`
- **Beschreibung:** Schaltet das Netzteil in den gewünschten Modus (`INDEPENDANT`, `SERIELL` oder `PARALLEL`).
- **SCPI-Befehl:** `OUTP:TRACK <0|1|2>`

#### `procedure saveInstState(memslot: integer);`
- **Beschreibung:** Speichert die aktuelle Konfiguration des Geräts in einen Speicherplatz (`memslot`: `1` bis `5`).
- **SCPI-Befehl:** `*SAV <slot>`

#### `procedure recallInstState(memslot: integer);`
- **Beschreibung:** Lädt eine Konfiguration aus einem Speicherplatz (`memslot`: `1` bis `5`).
- **SCPI-Befehl:** `*RCL <slot>`

---

## Nutzungsbeispiel (`socketclient.lpr`)

Ein einfaches Konsolenprogramm zur Demonstration der Ansteuerung:

```pascal
program socketclient;

{$mode objfpc}{$H+}

uses
  Sockets, SysUtils, SCPIviaEthernet, SiglentSPD3303X, Crt;

var
  SPD3303 : TSiglentSPD3303X;

begin
  // 1. Instanziieren
  SPD3303 := TSiglentSPD3303X.Create;
  try
    // 2. IP-Adresse einstellen (Standardport 5025 wird übernommen)
    SPD3303.SetIP_Adress('192.168.178.67');
    
    // 3. Verbindung aufbauen
    writeln('Verbinde mit dem Netzteil...');
    SPD3303.Connect;
    sleep(300); // Dem Gerät Zeit geben
    
    // 4. Kompatibilität prüfen
    SPD3303.SendIDN;
    sleep(300);
    writeln('Geräte-ID: ', SPD3303.getInstrumentID);
    
    if SPD3303.ConnectedInstrumentIsCompatible then
    begin
      writeln('Kompatibles Gerät erkannt.');
      
      // Spannung und Strom für CH1 einstellen
      SPD3303.setVoltage(1, 5.0); // 5.0 Volt
      SPD3303.setCurrent(1, 1.5); // 1.5 Ampere
      
      // Ausgang aktivieren
      writeln('Aktiviere Ausgang Kanal 1...');
      SPD3303.enableOutput(1);
      sleep(1000);
      
      // Messwerte abfragen
      writeln('Gemessene Spannung an CH1: ', SPD3303.measureVoltage(1):0:3, ' V');
      writeln('Gemessener Strom an CH1: ', SPD3303.measureCurrent(1):0:3, ' A');
      writeln('Gemessene Leistung an CH1: ', SPD3303.measurePower(1):0:3, ' W');
      
      // Ausgang wieder deaktivieren
      writeln('Deaktiviere Ausgang...');
      SPD3303.disableOutput(1);
    end
    else
    begin
      writeln('Fehler: Das angeschlossene Instrument ist nicht kompatibel!');
    end;
    
  finally
    // 5. Verbindung trennen und freigeben
    SPD3303.Disconnect;
    SPD3303.Free;
  end;
  
  writeln('Beendet. Drücken Sie Enter...');
  readln;
end.
```

---

## Wichtige Hinweise zur Hardware-Kommunikation

1. **Wartezeiten (`sleep`):** Nach dem Senden von Befehlen oder dem Verbindungsaufbau benötigt das Netzteil (wie viele SCPI-Geräte) eine kurze Verarbeitungszeit. Daher sind kleine Pausen (z. B. `sleep(300)`) im Programmablauf ratsam.
2. **Kanal 3 (`CH3`):** Beim SPD3303X können die Ausgänge über `enableOutput`/`disableOutput` für die Kanäle 1, 2 und 3 geschaltet werden. Kanal 3 ist der Hilfsausgang (meist USB oder Festspannungsausgang auf der Vorderseite).
3. **Zeilenenden (EOL):** Im Gegensatz zu herkömmlichen Tischgeräten verwendet das SPD3303X standardmäßig keine Zeilenendungen wie Linefeed (`#10`). Dies wird im Konstruktor von `TSiglentSPD3303X` durch `SetEOLString('')` automatisch berücksichtigt. Falls Sie die Basisklasse `TSCPIviaEthernet` für andere Geräte verwenden, passen Sie das Zeilenende ggf. mit `SetEOLString(#10)` oder `SetEOLString(#13#10)` an.

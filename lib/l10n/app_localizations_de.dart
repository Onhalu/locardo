// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Locardo';

  @override
  String get appTagline => 'Erkennst du, ob die Wanderung richtig geplant ist?';

  @override
  String get menuPlay => 'Spielen';

  @override
  String get menuHowToPlay => 'Spielanleitung';

  @override
  String get menuAbout => 'Über das Spiel';

  @override
  String get menuLanguage => 'Sprache';

  @override
  String bestScore(int score) {
    return 'Persönlicher Rekord: $score';
  }

  @override
  String streakLabel(int score) {
    return 'Serie: $score';
  }

  @override
  String get questionPromptTwo => 'Sind die Orte richtig geordnet?';

  @override
  String get questionPromptThree => 'Ist der mittlere Ort richtig?';

  @override
  String get answerCorrect => 'Richtig';

  @override
  String get answerIncorrect => 'Falsch';

  @override
  String get resultRight => 'Treffer! +1 Punkt';

  @override
  String get resultWrong => 'Fehler – die Serie endet';

  @override
  String get rowWasValid => 'Die Reihe war richtig angeordnet.';

  @override
  String get rowWasInvalid => 'Die Reihe war falsch angeordnet.';

  @override
  String transitionCards(int from, int to) {
    return 'Karte $from → $to';
  }

  @override
  String transitionValid(
    int fromZone,
    int toZone,
    int fromElevation,
    int toElevation,
  ) {
    return 'Z$fromZone → Z$toZone, V$fromElevation → V$toElevation: Beide Regeln sind erfüllt.';
  }

  @override
  String zoneBackwards(int fromZone, int toZone) {
    return 'Z$fromZone → Z$toZone: Zurück nach Westen ist nicht erlaubt.';
  }

  @override
  String elevationJump(int fromElevation, int toElevation) {
    return 'V$fromElevation → V$toElevation: Ein Sprung um zwei Höhenstufen ist nicht erlaubt.';
  }

  @override
  String get transitionOkShort => 'in Ordnung';

  @override
  String get transitionBadShort => 'Regel verletzt';

  @override
  String get nextChallenge => 'Weiter';

  @override
  String get showGameOver => 'Ergebnis anzeigen';

  @override
  String get mapTitle => 'Karte der Orte dieser Runde';

  @override
  String get mapHint =>
      'Tippe auf eine Region, um ihren Namen und ihre Zone zu sehen.';

  @override
  String mapRegionInfo(String region, int zone, String zoneName) {
    return '$region – Z$zone $zoneName';
  }

  @override
  String get mapSemantics => 'Karte Tschechiens mit den Orten dieser Aufgabe';

  @override
  String cardRegion(String region) {
    return 'Region: $region';
  }

  @override
  String elevationMeters(int meters) {
    return '$meters m ü. M.';
  }

  @override
  String cardSemantics(int position, String name) {
    return 'Karte $position: $name';
  }

  @override
  String get zone1 => 'Westliches Tor';

  @override
  String get zone2 => 'Herz Böhmens';

  @override
  String get zone3 => 'Böhmisch-Mährische Achse';

  @override
  String get zone4 => 'Mährische Pforte';

  @override
  String get elevation1 => 'bis ~500 m';

  @override
  String get elevation2 => '~500–1.000 m';

  @override
  String get elevation3 => 'über ~1.000 m';

  @override
  String get typeNature => 'Natur';

  @override
  String get typeHistorical => 'Geschichte';

  @override
  String get typeTechnical => 'Technik';

  @override
  String get typeCity => 'Stadt';

  @override
  String get zonesLegend => 'Zonen';

  @override
  String get gameOverTitle => 'Spielende';

  @override
  String gameOverScore(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Serie: $score Punkte',
      one: 'Serie: 1 Punkt',
    );
    return '$_temp0';
  }

  @override
  String get newRecord => 'Neuer persönlicher Rekord!';

  @override
  String get playAgain => 'Nochmal spielen';

  @override
  String get backToMenu => 'Menü';

  @override
  String get share => 'Ergebnis teilen';

  @override
  String shareText(int score, String url) {
    return 'Meine Serie in Locardo: $score. Schaffst du mehr? $url';
  }

  @override
  String shareRecordText(int score, String url) {
    return 'Neuer persönlicher Rekord in Locardo: $score! Schaffst du mehr? $url';
  }

  @override
  String get shareCopied => 'Ergebnis in die Zwischenablage kopiert.';

  @override
  String get leaderboardSoon =>
      'Eine Rangliste mit Anmeldung ist in Vorbereitung.';

  @override
  String get howToPlayTitle => 'Spielanleitung';

  @override
  String get howToIntro =>
      'Du siehst zwei Orte nebeneinander, bei drei Orten liegt der mittlere unten in der Mitte. Entscheide, ob die Wanderung beide Regeln einhält. Zonen und Höhen werden erst nach deiner Antwort aufgedeckt.';

  @override
  String get howToZoneTitle => 'Regel I – Geografie';

  @override
  String get howToZone =>
      'Tschechien ist von West nach Ost in 4 Zonen (Z1–Z4) eingeteilt. Der nächste Ort muss in derselben oder einer östlicheren Zone liegen. Zonen überspringen ist erlaubt, zurück nach Westen nicht.';

  @override
  String get howToElevationTitle => 'Regel II – Höhe';

  @override
  String get howToElevation =>
      'Jeder Ort gehört zu einer Höhenstufe V1 (bis ~500 m), V2 (~500–1.000 m) oder V3 (über ~1.000 m). Benachbarte Orte dürfen sich um höchstens eine Stufe unterscheiden; V1 ↔ V3 ist ein Fehler.';

  @override
  String get howToScoringTitle => 'Punkte';

  @override
  String get howToScoring =>
      'Für jede richtige Entscheidung gibt es einen Punkt. Der erste Fehler beendet die Serie. Ab 10 Punkten erscheinen auch Reihen mit drei Karten.';

  @override
  String get howToMapTitle => 'Karte';

  @override
  String get howToMap =>
      'Nach jeder Runde werden die Karten umgedreht und eine Karte zeigt, wo alle Orte liegen.';

  @override
  String get howToExampleTitle => 'Beispiele';

  @override
  String get howToExampleValid =>
      'Z1 V2 → Z3 V3: richtig (nach Osten, Höhe ändert sich um eine Stufe).';

  @override
  String get howToExampleInvalid =>
      'Z3 V1 → Z2 V1: falsch (zurück nach Westen).';

  @override
  String get howToExampleInvalid2 =>
      'Z2 V1 → Z2 V3: falsch (Sprung um zwei Höhenstufen).';

  @override
  String get howToPlaceholder =>
      'Die illustrierte Anleitung liefert der Autor später.';

  @override
  String get aboutTitle => 'Über das Spiel';

  @override
  String get aboutPlaceholder =>
      '[WIRD VOM AUTOR ERGÄNZT] Warum das Spiel entstanden ist, wie die Idee aufkam und die Beziehung zum Brettspiel Karetní výšlap.';

  @override
  String get aboutAuthorship =>
      'Spielmechanik, Regeln und Konzept sind Originalwerke des Projektinhabers.';

  @override
  String get licensesTitle => 'Quellen und Lizenzen';

  @override
  String get licenseMap =>
      'Regionsgrenzen: Natural Earth (gemeinfrei), naturalearthdata.com.';

  @override
  String get licenseCoordinates =>
      'Koordinaten der Orte: Wikipedia (cs.wikipedia.org).';

  @override
  String get licenseCards =>
      'Kartenillustrationen: Federzeichnungen von Karetní výšlap (limitlessdreams.cz), in der App mit transparentem Hintergrund.';

  @override
  String get cardDetailHint => 'Kartendetails anzeigen';

  @override
  String get cardDetailClose => 'Schließen';

  @override
  String get cardFaceFront => 'Vorderseite';

  @override
  String get cardFaceBack => 'Rückseite';

  @override
  String get cardFactTitle => 'Wissenswertes';

  @override
  String get cardFactLanguage => 'Tschechisch';

  @override
  String get cardWiki => 'Wikipedia';

  @override
  String get licenseSoftware => 'Softwarelizenzen';

  @override
  String get dataErrorTitle => 'Die Kartendaten sind ungültig';

  @override
  String get imageMissing => 'Bild nicht verfügbar';
}

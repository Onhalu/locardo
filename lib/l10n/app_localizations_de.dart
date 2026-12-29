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
  String get questionPromptTwo => 'Führt die Route richtig nach Osten?';

  @override
  String get questionHint =>
      'Von Westen nach Osten,\nohne Sprung zwischen Tiefland und Gebirge.';

  @override
  String get gameHowToPlayOpen => 'Spielanleitung öffnen';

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
  String resultWrongLifeLeft(int lives) {
    String _temp0 = intl.Intl.pluralLogic(
      lives,
      locale: localeName,
      other: '$lives Leben',
      one: '1 Leben',
    );
    return 'Fehler – noch $_temp0';
  }

  @override
  String get resultTimeoutLifeLeft => 'Zeit abgelaufen – noch ein Leben';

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
  String get shareDownload => 'Bild herunterladen';

  @override
  String get shareCopy => 'Ergebnis kopieren';

  @override
  String get shareFacebook => 'Facebook';

  @override
  String get shareX => 'X';

  @override
  String get shareDownloaded => 'Ergebnisbild wurde heruntergeladen.';

  @override
  String get shareCardHeadline => 'Meine Serie in Locardo';

  @override
  String get timeExpired => 'Zeit abgelaufen';

  @override
  String roundTimerSemantics(int seconds) {
    return 'Noch $seconds Sekunden';
  }

  @override
  String livesSemantics(int lives, int maxLives) {
    return 'Noch $lives von $maxLives Leben';
  }

  @override
  String get emailCaptureHeadline =>
      'Besuche diese Orte persönlich – nimm die erste Wander-Challenge an!';

  @override
  String get emailFieldLabel => 'E-Mail eingeben';

  @override
  String get emailInvalid => 'Bitte gib eine gültige E-Mail-Adresse ein.';

  @override
  String get emailConsentBeforeLink =>
      'Ich stimme dem Erhalt der kostenlosen Wander-Challenge und von Marketing-E-Mails der Limitless Dreams s.r.o. (IČO 22512195) zu. Details stehen in den ';

  @override
  String get emailPrivacyLinkLabel => 'Datenschutzhinweisen';

  @override
  String get emailConsentAfterLink => '.';

  @override
  String get emailDoubleOptInNote =>
      'An die angegebene Adresse kommt eine Bestätigungs-E-Mail (Double-Opt-in). Die Einwilligung kann jederzeit widerrufen werden.';

  @override
  String get emailSubmit => 'Absenden';

  @override
  String get emailSuccess =>
      'Fertig! Schau in dein Postfach und bestätige die Anmeldung.';

  @override
  String get emailErrorGeneric =>
      'Senden fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get emailErrorNotConfigured =>
      'Die Anmeldung ist noch nicht angebunden. Bitte versuche es später.';

  @override
  String get emailSkipPlayAgain => 'Überspringen und nochmal spielen';

  @override
  String get emailSkipMenu => 'Überspringen und zum Menü';

  @override
  String get emailContinueMenu => 'Zum Menü';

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
      'Für jede richtige Entscheidung gibt es einen Punkt. Du startest mit 2 Leben. Ein Fehler oder das Ablaufen der 15 Sekunden kostet 1 Leben. Der zweite Lebensverlust beendet die Serie. Ab Serie 5 dauert jede Runde 15 Sekunden. Ab 10 Punkten erscheinen auch Reihen mit drei Karten.';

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
  String get aboutOrigin =>
      'Locardo entstand mit Grok Bot (Grok 4.7), Flutter und Nano Banana 3 als Test eines geplanten Brettspiels.';

  @override
  String get aboutAuthor =>
      'Autor ist Ondřej Haluza (Limitless Dreams s.r.o.).';

  @override
  String get aboutGraphics =>
      'Die Kartenillustrationen wurden aus eigenen Fotos sowie aus Fotos auf Wikipedia / Wikimedia Commons bearbeitet. Autoren und Lizenzen stehen auf der Seite Quellen und Lizenzen.';

  @override
  String get aboutVyslapni =>
      'Das Kartenspiel Locardo unterstützt das Projekt Vyšlápni.cz – ein modernes Tourismusprojekt, das zum Wandern und Radfahren motiviert und Inspiration zum Entdecken neuer Orte bietet.';

  @override
  String get licensesTitle => 'Quellen und Lizenzen';

  @override
  String get licenseMap =>
      'Regionsgrenzen: Natural Earth (gemeinfrei), naturalearthdata.com.';

  @override
  String get licenseCoordinates =>
      'Koordinaten der Orte: Wikipedia (cs.wikipedia.org).';

  @override
  String get creditsIllustrationsTitle => 'Kartenillustrationen';

  @override
  String get creditsIntro =>
      'Die Kartenillustrationen basieren auf eigenen Fotos von Limitless Dreams s.r.o. sowie auf Quellfotos von Wikimedia Commons / Wikipedia. Die Quellbilder wurden mit Nano Banana 3 stilisiert und bearbeitet. Die ursprünglichen Urheber unterstützen oder befürworten dieses Spiel nicht. Abgeleitete Illustrationen auf Basis von CC-BY-SA-Werken stehen unter derselben CC-BY-SA-Lizenz wie bei der jeweiligen Karte angegeben.';

  @override
  String get creditsSearchHint => 'Karte, Ort oder Urheber suchen';

  @override
  String get creditsSearchEmpty => 'Keine Karte entspricht der Suche.';

  @override
  String get creditsNoticesLink =>
      'Drittanbieter-Softwarelizenzen: NOTICES.txt';

  @override
  String get creditsSourceCommons => 'Wikimedia Commons';

  @override
  String get creditsOwnPhoto => 'eigenes Foto © Limitless Dreams s.r.o.';

  @override
  String get creditsPhotoLabel => 'Foto:';

  @override
  String get creditsLicenseLabel => 'Lizenz';

  @override
  String get creditsAdapted => 'Bearbeitet (Stilisierung, Nano Banana 3).';

  @override
  String get creditsAdaptedShareAlike =>
      'Bearbeitet (Stilisierung, Nano Banana 3), weitergegeben unter';

  @override
  String get creditsPublicDomain => 'Gemeinfrei';

  @override
  String get creditsAuthorCommons => 'Beitragender auf Wikimedia Commons';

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
  String get cardWiki => 'Wikipedia';

  @override
  String get dataErrorTitle => 'Die Kartendaten sind ungültig';

  @override
  String get imageMissing => 'Bild nicht verfügbar';

  @override
  String get menuSupport => 'Unterstützen';

  @override
  String get homeTooltip => 'Startseite';

  @override
  String get footerPrivacy => 'Datenschutz';

  @override
  String get howToCard1Title => 'Ziel und Spielablauf';

  @override
  String get howToCard1Goal =>
      'Locardo lädt dich auf eine Wanderung durch Tschechien ein. Du beurteilst, ob die Orte als gültige Route von West nach Ost geordnet sind, ohne plötzliche Höhensprünge. Ziel ist die längste Serie richtiger Antworten.';

  @override
  String get howToCard1FlowTitle => 'So läuft eine Runde';

  @override
  String get howToCard1Flow =>
      'Du beginnst mit einem Kartenpaar und der Frage „Führt die Route richtig nach Osten?“. Ab Serie 10 kommt eine Pyramide aus drei Karten und die Frage „Ist der mittlere Ort richtig?“. Tippe eine Karte an, um sie zu vergrößern. Nach dem Aufdecken zeigen die Rückseite Zone, Höhe und eine kurze Wissenswertes-Notiz.';

  @override
  String get howToCard2Title => 'Codes auf der Kartenrückseite';

  @override
  String get howToZonesHeading => 'Geografische Zonen Z1–Z4';

  @override
  String get howToElevHeading => 'Höhenstufen V1–V3';

  @override
  String get howToZone1Regions => 'Regionen Karlsbad, Pilsen und Aussig';

  @override
  String get howToZone2Regions => 'Prag, Mittelböhmen, Südböhmen, Reichenberg';

  @override
  String get howToZone3Regions => 'Königgrätz, Pardubitz, Hochland, Südmähren';

  @override
  String get howToZone4Regions => 'Olmütz, Zlín und Mährisch-Schlesien';

  @override
  String get howToWest => 'WESTEN';

  @override
  String get howToEast => 'OSTEN';

  @override
  String get howToV3 => 'Gebirge und Kammwege, über ~1.000 m';

  @override
  String get howToV2 => 'Bergland und Vorland, ~500–1.000 m';

  @override
  String get howToV1 => 'Tiefland und Hügelland, bis ~500 m';

  @override
  String get howToMeters500 => '500 m';

  @override
  String get howToMeters1000 => '1.000 m';

  @override
  String get howToCard2ExamplesHeading => 'Verbindungsbeispiele';

  @override
  String get howToCard2CorrectReason => 'Z1 → Z3: nach Osten, Höhe +1';

  @override
  String get howToCard2IncorrectReason => 'Z4 → Z2: Rückkehr nach Westen';

  @override
  String get howToCard3Title => 'Gültige Verbindung';

  @override
  String get howToCond1Title =>
      'Bedingung I · Geografische Richtung (West → Ost)';

  @override
  String get howToCond1Pill => 'Z der rechten Karte ≥ Z der linken Karte';

  @override
  String get howToCond1Body =>
      'Die Route darf bleiben oder vorangehen; zurück geht nicht.';

  @override
  String get howToExForward => 'Schritt nach vorn';

  @override
  String get howToExSkip => 'Überspringen ist erlaubt';

  @override
  String get howToExBack => 'Rückschritt = Fehler';

  @override
  String get howToCond2Title =>
      'Bedingung II · Fließende Höhe (Bewegung im Gelände)';

  @override
  String get howToCond2Pill => 'Differenz der V-Codes ≤ 1';

  @override
  String get howToCond2Body =>
      'Steigen, sinken und bleiben ist erlaubt — ein Sprung um zwei Stufen nicht.';

  @override
  String get howToExUp => 'Anstieg um 1 Stufe';

  @override
  String get howToExDown => 'Abstieg um 1 Stufe';

  @override
  String get howToExJump => 'Sprung um 2 = Fehler';

  @override
  String get howToBothRules => 'Beide Bedingungen müssen zugleich gelten.';

  @override
  String howToPage(int current, int total) {
    return '$current / $total';
  }

  @override
  String get howToPrev => 'Vorherige Karte';

  @override
  String get howToNext => 'Nächste Karte';

  @override
  String get cookieBannerText =>
      'Wir verwenden Analyse-Cookies (Google Analytics), um das Spiel zu verbessern.';

  @override
  String get cookieBannerPrivacyLink => 'Datenschutz';

  @override
  String get cookieBannerAccept => 'Akzeptieren';

  @override
  String get cookieBannerReject => 'Ablehnen';

  @override
  String get creditsCookieSettingsLink => 'Cookie-Einstellungen';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'Locardo';

  @override
  String get appTagline => 'Poznáš, jestli je výšlap naplánovaný správně?';

  @override
  String get menuPlay => 'Hrát';

  @override
  String get menuHowToPlay => 'Jak hrát';

  @override
  String get menuAbout => 'O hře';

  @override
  String get menuLanguage => 'Jazyk';

  @override
  String bestScore(int score) {
    return 'Osobní rekord: $score';
  }

  @override
  String streakLabel(int score) {
    return 'Série: $score';
  }

  @override
  String get questionPromptTwo => 'Vede trasa správně na východ?';

  @override
  String get questionHint =>
      'Od západu na východ,\nbez skoku mezi nížinou a horami.';

  @override
  String get gameHowToPlayOpen => 'Otevřít Jak hrát';

  @override
  String get questionPromptThree => 'Je prostřední lokace správně?';

  @override
  String get answerCorrect => 'Správně';

  @override
  String get answerIncorrect => 'Špatně';

  @override
  String get resultRight => 'Trefa! +1 bod';

  @override
  String get resultWrong => 'Chyba – série končí';

  @override
  String resultWrongLifeLeft(int lives) {
    String _temp0 = intl.Intl.pluralLogic(
      lives,
      locale: localeName,
      other: '$lives životů',
      few: '$lives životy',
      one: '1 život',
    );
    return 'Chyba – zbývá $_temp0';
  }

  @override
  String get resultTimeoutLifeLeft => 'Vypršel čas – zbývá ještě život';

  @override
  String get rowWasValid => 'Řada byla seřazená správně.';

  @override
  String get rowWasInvalid => 'Řada byla seřazená špatně.';

  @override
  String transitionCards(int from, int to) {
    return '$from. → $to. karta';
  }

  @override
  String transitionValid(
    int fromZone,
    int toZone,
    int fromElevation,
    int toElevation,
  ) {
    return 'Z$fromZone → Z$toZone, V$fromElevation → V$toElevation: obě pravidla platí.';
  }

  @override
  String zoneBackwards(int fromZone, int toZone) {
    return 'Z$fromZone → Z$toZone: zpátky na západ se jít nesmí.';
  }

  @override
  String elevationJump(int fromElevation, int toElevation) {
    return 'V$fromElevation → V$toElevation: skok o dvě výšková pásma není povolen.';
  }

  @override
  String get transitionOkShort => 'v pořádku';

  @override
  String get transitionBadShort => 'porušení pravidla';

  @override
  String get nextChallenge => 'Další';

  @override
  String get showGameOver => 'Zobrazit výsledek';

  @override
  String get mapTitle => 'Mapa posuzovaných míst';

  @override
  String get mapHint => 'Klepnutím na kraj zobrazíš jeho název a zónu.';

  @override
  String mapRegionInfo(String region, int zone, String zoneName) {
    return '$region – Z$zone $zoneName';
  }

  @override
  String get mapSemantics => 'Mapa Česka s vyznačenými místy z této výzvy';

  @override
  String cardRegion(String region) {
    return 'Kraj: $region';
  }

  @override
  String elevationMeters(int meters) {
    return '$meters m n. m.';
  }

  @override
  String cardSemantics(int position, String name) {
    return 'Karta $position: $name';
  }

  @override
  String get zone1 => 'Západní brána';

  @override
  String get zone2 => 'Srdce Čech';

  @override
  String get zone3 => 'Českomoravská osa';

  @override
  String get zone4 => 'Moravská brána';

  @override
  String get elevation1 => 'do ~500 m';

  @override
  String get elevation2 => '~500–1 000 m';

  @override
  String get elevation3 => 'nad ~1 000 m';

  @override
  String get typeNature => 'Přírodní';

  @override
  String get typeHistorical => 'Historická';

  @override
  String get typeTechnical => 'Technická';

  @override
  String get typeCity => 'Město';

  @override
  String get zonesLegend => 'Zóny';

  @override
  String get gameOverTitle => 'Konec hry';

  @override
  String gameOverScore(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Série: $score bodů',
      few: 'Série: $score body',
      one: 'Série: 1 bod',
    );
    return '$_temp0';
  }

  @override
  String get newRecord => 'Nový osobní rekord!';

  @override
  String get playAgain => 'Hrát znovu';

  @override
  String get backToMenu => 'Menu';

  @override
  String get share => 'Sdílet výsledek';

  @override
  String shareText(int score, String url) {
    return 'Moje série v Locardu: $score. Zkus ji překonat! $url';
  }

  @override
  String shareRecordText(int score, String url) {
    return 'Nový osobní rekord v Locardu: $score! Zkus ho překonat! $url';
  }

  @override
  String get shareCopied => 'Výsledek je zkopírovaný ve schránce.';

  @override
  String get shareDownload => 'Stáhnout obrázek';

  @override
  String get shareCopy => 'Kopírovat výsledek';

  @override
  String get shareFacebook => 'Facebook';

  @override
  String get shareX => 'X';

  @override
  String get shareDownloaded => 'Obrázek výsledku je stažený.';

  @override
  String get shareCardHeadline => 'Moje série v Locardu';

  @override
  String get timeExpired => 'Vypršel čas';

  @override
  String roundTimerSemantics(int seconds) {
    return 'Zbývá $seconds sekund';
  }

  @override
  String livesSemantics(int lives, int maxLives) {
    return 'Zbývá $lives z $maxLives životů';
  }

  @override
  String get emailCaptureHeadline =>
      'Navštiv tato místa osobně – přijmi první turistickou výzvu!';

  @override
  String get emailFieldLabel => 'Zadej e-mail';

  @override
  String get emailInvalid => 'Zadej platnou e-mailovou adresu.';

  @override
  String get emailConsentBeforeLink =>
      'Souhlasím se zasláním turistické výzvy zdarma a marketingových e-mailů od Limitless Dreams s.r.o. (IČO 22512195). Podrobnosti najdeš v dokumentu ';

  @override
  String get emailPrivacyLinkLabel => 'Zásady ochrany osobních údajů';

  @override
  String get emailConsentAfterLink => '.';

  @override
  String get emailDoubleOptInNote =>
      'Na zadanou adresu přijde potvrzovací e-mail (double opt-in). Souhlas můžeš kdykoli odvolat.';

  @override
  String get emailSubmit => 'Odeslat';

  @override
  String get emailSuccess => 'Hotovo! Mrkni do e-mailu a potvrď přihlášení.';

  @override
  String get emailErrorGeneric =>
      'Odeslání se nepovedlo. Zkus to prosím znovu.';

  @override
  String get emailErrorNotConfigured =>
      'Odběr zatím není napojený. Zkus to prosím později.';

  @override
  String get emailSkipPlayAgain => 'Přeskočit a hrát znovu';

  @override
  String get emailSkipMenu => 'Přeskočit a jít do menu';

  @override
  String get emailContinueMenu => 'Do menu';

  @override
  String get leaderboardSoon => 'Žebříček s přihlášením připravujeme.';

  @override
  String get howToPlayTitle => 'Jak hrát';

  @override
  String get howToIntro =>
      'Uvidíš dvě místa vedle sebe, u tří míst je prostřední dole uprostřed. Rozhodni, jestli by výšlap dodržel obě pravidla. Zóny a výšky se ukážou až po tvé odpovědi.';

  @override
  String get howToZoneTitle => 'Pravidlo I – Geografie';

  @override
  String get howToZone =>
      'Česko je rozdělené do 4 zón od západu na východ (Z1–Z4). Další místo musí být ve stejné nebo východnější zóně. Zóny přeskakovat smíš, vracet se na západ ne.';

  @override
  String get howToElevationTitle => 'Pravidlo II – Výška';

  @override
  String get howToElevation =>
      'Každé místo patří do výškového pásma V1 (do ~500 m), V2 (~500–1 000 m) nebo V3 (nad ~1 000 m). Sousední místa se smí lišit nejvýš o jedno pásmo, skok V1 ↔ V3 je chyba.';

  @override
  String get howToScoringTitle => 'Body';

  @override
  String get howToScoring =>
      'Za každé správné rozhodnutí získáš bod. Máš 2 životy. Chyba nebo vypršení 15 sekund stojí 1 život. Druhá ztráta života sérii ukončí. Od série 5 běží na každé kolo 15 sekund. Od 10 bodů se začnou objevovat i trojice karet.';

  @override
  String get howToMapTitle => 'Mapa';

  @override
  String get howToMap =>
      'Po každém kole se karty otočí a mapa ukáže, kde všechna posuzovaná místa leží.';

  @override
  String get howToExampleTitle => 'Příklady';

  @override
  String get howToExampleValid =>
      'Z1 V2 → Z3 V3: správně (posun na východ, výška o jedno pásmo).';

  @override
  String get howToExampleInvalid => 'Z3 V1 → Z2 V1: špatně (návrat na západ).';

  @override
  String get howToExampleInvalid2 =>
      'Z2 V1 → Z2 V3: špatně (skok o dvě výšková pásma).';

  @override
  String get howToPlaceholder => 'Grafickou podobu návodu dodá autor později.';

  @override
  String get aboutTitle => 'O hře';

  @override
  String get aboutOrigin =>
      'Locardo vzniklo pomocí nástrojů Grok Bot (Grok 4.7), Flutter a Nano Banana 3 jako zkouška připravované deskové hry.';

  @override
  String get aboutAuthor =>
      'Autorem je Ondřej Haluza (Limitless Dreams s.r.o.).';

  @override
  String get aboutGraphics =>
      'Ilustrace karet vycházejí z vlastních fotografií a z fotografií na Wikipedii / Wikimedia Commons. Podrobný přehled autorů a licencí najdeš na stránce Zdroje a licence.';

  @override
  String get aboutVyslapni =>
      'Karetní hra Locardo podporuje projekt Vyšlápni.cz – moderní turistický projekt, který motivuje k pěší turistice i cykloturistice a přináší inspiraci k objevování nových míst.';

  @override
  String get licensesTitle => 'Zdroje a licence';

  @override
  String get licenseMap =>
      'Hranice krajů: Natural Earth (public domain), naturalearthdata.com.';

  @override
  String get licenseCoordinates =>
      'Souřadnice míst: Wikipedie (cs.wikipedia.org).';

  @override
  String get creditsIllustrationsTitle => 'Ilustrace karet';

  @override
  String get creditsIntro =>
      'Ilustrace karet vycházejí z vlastních fotografií Limitless Dreams s.r.o. a ze zdrojových fotografií z Wikimedia Commons / Wikipedie. Zdrojové fotografie byly výtvarně stylizovány a upraveny pomocí nástroje Nano Banana 3. Původní autoři tuto hru neschvalují ani nesponzorují. Upravené ilustrace vytvořené z podkladů pod licencí CC BY-SA jsou dále šířeny pod stejnou licencí CC BY-SA, jak je uvedeno u jednotlivých karet.';

  @override
  String get creditsSearchHint => 'Hledat kartu, místo nebo autora';

  @override
  String get creditsSearchEmpty => 'Žádná karta neodpovídá hledání.';

  @override
  String get creditsNoticesLink =>
      'Licence softwaru třetích stran: NOTICES.txt';

  @override
  String get creditsSourceCommons => 'Wikimedia Commons';

  @override
  String get creditsOwnPhoto => 'vlastní fotografie © Limitless Dreams s.r.o.';

  @override
  String get creditsPhotoLabel => 'foto:';

  @override
  String get creditsLicenseLabel => 'licence';

  @override
  String get creditsAdapted => 'Upraveno (stylizace, Nano Banana 3).';

  @override
  String get creditsAdaptedShareAlike =>
      'Upraveno (stylizace, Nano Banana 3), šířeno pod';

  @override
  String get creditsPublicDomain => 'Volné dílo';

  @override
  String get creditsAuthorCommons => 'autor z Wikimedia Commons';

  @override
  String get cardDetailHint => 'Zobrazit detail karty';

  @override
  String get cardDetailClose => 'Zavřít';

  @override
  String get cardFaceFront => 'Líc';

  @override
  String get cardFaceBack => 'Rub';

  @override
  String get cardFactTitle => 'Zajímavost';

  @override
  String get cardWiki => 'Wikipedia';

  @override
  String get dataErrorTitle => 'Data karet nejsou platná';

  @override
  String get imageMissing => 'Obrázek není k dispozici';

  @override
  String get menuSupport => 'Podpořit';

  @override
  String get homeTooltip => 'Domů';

  @override
  String get footerPrivacy => 'Ochrana osobních údajů';

  @override
  String get howToCard1Title => 'Cíl hry a průběh kola';

  @override
  String get howToCard1Goal =>
      'Locardo tě zve na výšlap napříč Českem. Posuzuješ, jestli jsou místa seřazená jako platná trasa od západu na východ, bez náhlých skoků ve výšce. Cílem je udržet co nejdelší sérii správných odpovědí.';

  @override
  String get howToCard1FlowTitle => 'Jak probíhá kolo';

  @override
  String get howToCard1Flow =>
      'Začínáš dvojicí karet a otázkou „Vede trasa správně na východ?“. Od série 10 přichází pyramida tří karet a otázka „Je prostřední lokace správně?“. Klepnutím libovolnou kartu přiblížíš. Po odhalení se na rubu dozvíš zónu, výšku a krátkou zajímavost.';

  @override
  String get howToCard2Title => 'Kódy na rubu karty';

  @override
  String get howToZonesHeading => 'Geografické zóny Z1–Z4';

  @override
  String get howToElevHeading => 'Výšková pásma V1–V3';

  @override
  String get howToZone1Regions => 'Karlovarský, Plzeňský, Ústecký kraj';

  @override
  String get howToZone2Regions =>
      'Praha, Středočeský, Jihočeský, Liberecký kraj';

  @override
  String get howToZone3Regions =>
      'Královéhradecký, Pardubický, Vysočina, Jihomoravský kraj';

  @override
  String get howToZone4Regions => 'Olomoucký, Zlínský, Moravskoslezský kraj';

  @override
  String get howToWest => 'ZÁPAD';

  @override
  String get howToEast => 'VÝCHOD';

  @override
  String get howToV3 => 'hornatiny a hřebenové trasy, nad ~1 000 m';

  @override
  String get howToV2 => 'vrchoviny a podhůří, ~500–1 000 m';

  @override
  String get howToV1 => 'nížiny a pahorkatiny, do ~500 m';

  @override
  String get howToMeters500 => '500 m';

  @override
  String get howToMeters1000 => '1 000 m';

  @override
  String get howToCard2ExamplesHeading => 'Příklady spojení';

  @override
  String get howToCard2CorrectReason =>
      'Z1 → Z3: postup na východ, výška o 1 pásmo';

  @override
  String get howToCard2IncorrectReason => 'Z4 → Z2: vracíš se na západ';

  @override
  String get howToCard3Title => 'Správné spojení';

  @override
  String get howToCond1Title =>
      'Podmínka I · Geografický směr (západ → východ)';

  @override
  String get howToCond1Pill => 'Z pravé karty ≥ Z levé karty';

  @override
  String get howToCond1Body =>
      'Trasa může stagnovat nebo postupovat vpřed; zpátečka je zakázána.';

  @override
  String get howToExForward => 'postup vpřed';

  @override
  String get howToExSkip => 'přeskok je povolen';

  @override
  String get howToExBack => 'pokles = chyba';

  @override
  String get howToCond2Title =>
      'Podmínka II · Výšková plynulost (pohyb v terénu)';

  @override
  String get howToCond2Pill => 'rozdíl V kódů ≤ 1';

  @override
  String get howToCond2Body =>
      'Stoupat, klesat i stagnovat smíte — skok o dvě pásma ne.';

  @override
  String get howToExUp => 'stoupání o 1 pásmo';

  @override
  String get howToExDown => 'klesání o 1 pásmo';

  @override
  String get howToExJump => 'skok o 2 = chyba';

  @override
  String get howToBothRules => 'Obě podmínky musí platit současně.';

  @override
  String howToPage(int current, int total) {
    return '$current / $total';
  }

  @override
  String get howToPrev => 'Předchozí karta';

  @override
  String get howToNext => 'Další karta';

  @override
  String get cookieBannerText =>
      'Ke zlepšování hry používáme analytické cookies (Google Analytics).';

  @override
  String get cookieBannerPrivacyLink => 'Ochrana osobních údajů';

  @override
  String get cookieBannerAccept => 'Přijmout';

  @override
  String get cookieBannerReject => 'Odmítnout';

  @override
  String get creditsCookieSettingsLink => 'Nastavení cookies';
}

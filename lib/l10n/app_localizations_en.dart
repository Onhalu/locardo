// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Locardo';

  @override
  String get appTagline => 'Can you tell whether the hike is planned right?';

  @override
  String get menuPlay => 'Play';

  @override
  String get menuHowToPlay => 'How to play';

  @override
  String get menuAbout => 'About';

  @override
  String get menuLanguage => 'Language';

  @override
  String bestScore(int score) {
    return 'Personal best: $score';
  }

  @override
  String streakLabel(int score) {
    return 'Streak: $score';
  }

  @override
  String get questionPromptTwo => 'Is the route heading east correctly?';

  @override
  String get questionHint =>
      'From west to east,\nwithout jumping between lowlands and mountains.';

  @override
  String get gameHowToPlayOpen => 'Open How to play';

  @override
  String get questionPromptThree => 'Is the middle location correct?';

  @override
  String get answerCorrect => 'Correct';

  @override
  String get answerIncorrect => 'Incorrect';

  @override
  String get resultRight => 'Well done! +1 point';

  @override
  String get resultWrong => 'Wrong – the streak ends';

  @override
  String resultWrongLifeLeft(int lives) {
    String _temp0 = intl.Intl.pluralLogic(
      lives,
      locale: localeName,
      other: '$lives lives left',
      one: '1 life left',
    );
    return 'Wrong – $_temp0';
  }

  @override
  String get resultTimeoutLifeLeft => 'Time\'s up – one life left';

  @override
  String get rowWasValid => 'The row was in a correct order.';

  @override
  String get rowWasInvalid => 'The row was in a wrong order.';

  @override
  String transitionCards(int from, int to) {
    return 'Card $from → $to';
  }

  @override
  String transitionValid(
    int fromZone,
    int toZone,
    int fromElevation,
    int toElevation,
  ) {
    return 'Z$fromZone → Z$toZone, V$fromElevation → V$toElevation: both rules are met.';
  }

  @override
  String zoneBackwards(int fromZone, int toZone) {
    return 'Z$fromZone → Z$toZone: going back to the west is not allowed.';
  }

  @override
  String elevationJump(int fromElevation, int toElevation) {
    return 'V$fromElevation → V$toElevation: jumping two elevation categories is not allowed.';
  }

  @override
  String get transitionOkShort => 'valid';

  @override
  String get transitionBadShort => 'rule broken';

  @override
  String get nextChallenge => 'Next';

  @override
  String get showGameOver => 'Show result';

  @override
  String get mapTitle => 'Map of the places in this round';

  @override
  String get mapHint => 'Tap a region to see its name and zone.';

  @override
  String mapRegionInfo(String region, int zone, String zoneName) {
    return '$region – Z$zone $zoneName';
  }

  @override
  String get mapSemantics =>
      'Map of Czechia with the places from this challenge';

  @override
  String cardRegion(String region) {
    return 'Region: $region';
  }

  @override
  String elevationMeters(int meters) {
    return '$meters m a.s.l.';
  }

  @override
  String cardSemantics(int position, String name) {
    return 'Card $position: $name';
  }

  @override
  String get zone1 => 'Western Gate';

  @override
  String get zone2 => 'Heart of Bohemia';

  @override
  String get zone3 => 'Bohemian-Moravian Axis';

  @override
  String get zone4 => 'Moravian Gate';

  @override
  String get elevation1 => 'up to ~500 m';

  @override
  String get elevation2 => '~500–1,000 m';

  @override
  String get elevation3 => 'above ~1,000 m';

  @override
  String get typeNature => 'Nature';

  @override
  String get typeHistorical => 'Historical';

  @override
  String get typeTechnical => 'Technical';

  @override
  String get typeCity => 'City';

  @override
  String get zonesLegend => 'Zones';

  @override
  String get gameOverTitle => 'Game over';

  @override
  String gameOverScore(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Streak: $score points',
      one: 'Streak: 1 point',
    );
    return '$_temp0';
  }

  @override
  String get newRecord => 'New personal best!';

  @override
  String get playAgain => 'Play again';

  @override
  String get backToMenu => 'Menu';

  @override
  String get share => 'Share result';

  @override
  String shareText(int score, String url) {
    return 'My Locardo streak: $score. Can you beat it? $url';
  }

  @override
  String shareRecordText(int score, String url) {
    return 'New personal best in Locardo: $score! Can you beat it? $url';
  }

  @override
  String get shareCopied => 'Result copied to the clipboard.';

  @override
  String get shareDownload => 'Download image';

  @override
  String get shareCopy => 'Copy result';

  @override
  String get shareFacebook => 'Facebook';

  @override
  String get shareX => 'X';

  @override
  String get shareDownloaded => 'Result image downloaded.';

  @override
  String get shareCardHeadline => 'My Locardo streak';

  @override
  String get timeExpired => 'Time\'s up';

  @override
  String roundTimerSemantics(int seconds) {
    return '$seconds seconds left';
  }

  @override
  String livesSemantics(int lives, int maxLives) {
    return '$lives of $maxLives lives left';
  }

  @override
  String get emailCaptureHeadline =>
      'Visit these places in person – accept the first hiking challenge!';

  @override
  String get emailFieldLabel => 'Enter e-mail';

  @override
  String get emailInvalid => 'Enter a valid e-mail address.';

  @override
  String get emailConsentBeforeLink =>
      'I agree to receive the free hiking challenge and marketing emails from Limitless Dreams s.r.o. (Company ID 22512195). Details are in the ';

  @override
  String get emailPrivacyLinkLabel => 'Privacy Policy';

  @override
  String get emailConsentAfterLink => '.';

  @override
  String get emailDoubleOptInNote =>
      'A confirmation e-mail (double opt-in) will arrive at the address you entered. You can withdraw consent at any time.';

  @override
  String get emailSubmit => 'Submit';

  @override
  String get emailSuccess => 'Done! Check your inbox and confirm the sign-up.';

  @override
  String get emailErrorGeneric => 'Sending failed. Please try again.';

  @override
  String get emailErrorNotConfigured =>
      'Sign-up is not connected yet. Please try again later.';

  @override
  String get emailSkipPlayAgain => 'Skip and play again';

  @override
  String get emailSkipMenu => 'Skip and go to menu';

  @override
  String get emailContinueMenu => 'Go to menu';

  @override
  String get leaderboardSoon => 'A leaderboard with sign-in is coming soon.';

  @override
  String get howToPlayTitle => 'How to play';

  @override
  String get howToIntro =>
      'You will see two places side by side; with three places the middle one sits centered below. Decide whether the hike would follow both rules. Zones and elevations are revealed only after you answer.';

  @override
  String get howToZoneTitle => 'Rule I – Geography';

  @override
  String get howToZone =>
      'Czechia is split into 4 zones from west to east (Z1–Z4). The next place must be in the same or a more eastern zone. You may skip zones, but never go back west.';

  @override
  String get howToElevationTitle => 'Rule II – Elevation';

  @override
  String get howToElevation =>
      'Every place belongs to an elevation category V1 (up to ~500 m), V2 (~500–1,000 m) or V3 (above ~1,000 m). Neighbouring places may differ by at most one category; V1 ↔ V3 is a mistake.';

  @override
  String get howToScoringTitle => 'Scoring';

  @override
  String get howToScoring =>
      'Each correct decision earns a point. You start with 2 lives. A wrong answer or a 15-second timeout costs 1 life. Losing the second life ends the streak. From a streak of 5, each round lasts 15 seconds. From 10 points on, three-card rows appear as well.';

  @override
  String get howToMapTitle => 'Map';

  @override
  String get howToMap =>
      'After every round the cards flip and a map shows where all the places are.';

  @override
  String get howToExampleTitle => 'Examples';

  @override
  String get howToExampleValid =>
      'Z1 V2 → Z3 V3: correct (moving east, elevation changes by one).';

  @override
  String get howToExampleInvalid =>
      'Z3 V1 → Z2 V1: incorrect (going back west).';

  @override
  String get howToExampleInvalid2 =>
      'Z2 V1 → Z2 V3: incorrect (jump of two elevation categories).';

  @override
  String get howToPlaceholder =>
      'The illustrated version of these instructions will be provided by the author.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutOrigin =>
      'Locardo was built with Grok Bot (Grok 4.7), Flutter, and Nano Banana 3 as a test of an upcoming board game.';

  @override
  String get aboutAuthor =>
      'The author is Ondřej Haluza (Limitless Dreams s.r.o.).';

  @override
  String get aboutGraphics =>
      'The card illustrations were adapted from original photographs and from photographs on Wikipedia / Wikimedia Commons. Authors and licenses are listed on the Sources and licenses page.';

  @override
  String get aboutVyslapni =>
      'The Locardo card game supports Vyšlápni.cz – a modern outdoor project that encourages hiking and cycling and brings inspiration for discovering new places.';

  @override
  String get licensesTitle => 'Sources and licenses';

  @override
  String get licenseMap =>
      'Region boundaries: Natural Earth (public domain), naturalearthdata.com.';

  @override
  String get licenseCoordinates =>
      'Place coordinates: Wikipedia (cs.wikipedia.org).';

  @override
  String get creditsIllustrationsTitle => 'Card illustrations';

  @override
  String get creditsIntro =>
      'Card illustrations are based on original photographs by Limitless Dreams s.r.o. and source photographs from Wikimedia Commons / Wikipedia. Source images were stylized and adapted using Nano Banana 3. The original authors do not endorse this game. Derivative illustrations based on CC BY-SA works are shared under the same CC BY-SA license as listed for each card.';

  @override
  String get creditsSearchHint => 'Search card, place or author';

  @override
  String get creditsSearchEmpty => 'No cards match this search.';

  @override
  String get creditsNoticesLink => 'Third-party software licenses: NOTICES.txt';

  @override
  String get creditsSourceCommons => 'Wikimedia Commons';

  @override
  String get creditsOwnPhoto => 'original photograph © Limitless Dreams s.r.o.';

  @override
  String get creditsPhotoLabel => 'photo:';

  @override
  String get creditsLicenseLabel => 'license';

  @override
  String get creditsAdapted => 'Adapted (stylization, Nano Banana 3).';

  @override
  String get creditsAdaptedShareAlike =>
      'Adapted (stylization, Nano Banana 3), shared under';

  @override
  String get creditsPublicDomain => 'Public domain';

  @override
  String get creditsAuthorCommons => 'Wikimedia Commons contributor';

  @override
  String get cardDetailHint => 'Show card details';

  @override
  String get cardDetailClose => 'Close';

  @override
  String get cardFaceFront => 'Front';

  @override
  String get cardFaceBack => 'Back';

  @override
  String get cardFactTitle => 'Did you know';

  @override
  String get cardWiki => 'Wikipedia';

  @override
  String get dataErrorTitle => 'Card data is invalid';

  @override
  String get imageMissing => 'Image not available';

  @override
  String get menuSupport => 'Support';

  @override
  String get homeTooltip => 'Home';

  @override
  String get footerPrivacy => 'Privacy policy';

  @override
  String get howToCard1Title => 'Goal and how a round works';

  @override
  String get howToCard1Goal =>
      'Locardo invites you on a hike across Czechia. You judge whether the places form a valid route from west to east, without sudden jumps in elevation. The aim is the longest streak of correct answers you can hold.';

  @override
  String get howToCard1FlowTitle => 'How a round goes';

  @override
  String get howToCard1Flow =>
      'You start with a pair of cards and the question “Is the route heading east correctly?”. From a streak of 10, a three-card pyramid appears and the question becomes “Is the middle location correct?”. Tap any card to zoom in. After the reveal, the back shows the zone, the elevation and a short fun fact.';

  @override
  String get howToCard2Title => 'Codes on the back of a card';

  @override
  String get howToZonesHeading => 'Geographic zones Z1–Z4';

  @override
  String get howToElevHeading => 'Elevation bands V1–V3';

  @override
  String get howToZone1Regions => 'Karlovy Vary, Plzeň and Ústí regions';

  @override
  String get howToZone2Regions =>
      'Prague, Central Bohemia, South Bohemia, Liberec';

  @override
  String get howToZone3Regions =>
      'Hradec Králové, Pardubice, Vysočina, South Moravia';

  @override
  String get howToZone4Regions => 'Olomouc, Zlín and Moravian-Silesian regions';

  @override
  String get howToWest => 'WEST';

  @override
  String get howToEast => 'EAST';

  @override
  String get howToV3 => 'mountains and ridge routes, above ~1,000 m';

  @override
  String get howToV2 => 'highlands and foothills, ~500–1,000 m';

  @override
  String get howToV1 => 'lowlands and hills, up to ~500 m';

  @override
  String get howToMeters500 => '500 m';

  @override
  String get howToMeters1000 => '1,000 m';

  @override
  String get howToCard2ExamplesHeading => 'Link examples';

  @override
  String get howToCard2CorrectReason =>
      'Z1 → Z3: moving east, elevation changes by 1';

  @override
  String get howToCard2IncorrectReason => 'Z4 → Z2: turning back west';

  @override
  String get howToCard3Title => 'A valid link';

  @override
  String get howToCond1Title =>
      'Condition I · Geographic direction (west → east)';

  @override
  String get howToCond1Pill => 'Right card’s Z ≥ left card’s Z';

  @override
  String get howToCond1Body =>
      'The route may stay put or move forward; turning back is not allowed.';

  @override
  String get howToExForward => 'moving forward';

  @override
  String get howToExSkip => 'skipping ahead is allowed';

  @override
  String get howToExBack => 'a drop is a mistake';

  @override
  String get howToCond2Title =>
      'Condition II · Smooth elevation (moving over the land)';

  @override
  String get howToCond2Pill => 'difference of V codes ≤ 1';

  @override
  String get howToCond2Body =>
      'You may climb, descend or stay level — not jump two bands.';

  @override
  String get howToExUp => 'climb of 1 band';

  @override
  String get howToExDown => 'descent of 1 band';

  @override
  String get howToExJump => 'a jump of 2 is a mistake';

  @override
  String get howToBothRules => 'Both conditions must hold at once.';

  @override
  String howToPage(int current, int total) {
    return '$current / $total';
  }

  @override
  String get howToPrev => 'Previous card';

  @override
  String get howToNext => 'Next card';

  @override
  String get cookieBannerText =>
      'We use analytics cookies (Google Analytics) to improve the game.';

  @override
  String get cookieBannerPrivacyLink => 'Privacy policy';

  @override
  String get cookieBannerAccept => 'Accept';

  @override
  String get cookieBannerReject => 'Reject';

  @override
  String get creditsCookieSettingsLink => 'Cookie settings';
}

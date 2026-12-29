import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('cs'),
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In cs, this message translates to:
  /// **'Locardo'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In cs, this message translates to:
  /// **'Poznáš, jestli je výšlap naplánovaný správně?'**
  String get appTagline;

  /// No description provided for @menuPlay.
  ///
  /// In cs, this message translates to:
  /// **'Hrát'**
  String get menuPlay;

  /// No description provided for @menuHowToPlay.
  ///
  /// In cs, this message translates to:
  /// **'Jak hrát'**
  String get menuHowToPlay;

  /// No description provided for @menuAbout.
  ///
  /// In cs, this message translates to:
  /// **'O hře'**
  String get menuAbout;

  /// No description provided for @menuLanguage.
  ///
  /// In cs, this message translates to:
  /// **'Jazyk'**
  String get menuLanguage;

  /// No description provided for @bestScore.
  ///
  /// In cs, this message translates to:
  /// **'Osobní rekord: {score}'**
  String bestScore(int score);

  /// No description provided for @streakLabel.
  ///
  /// In cs, this message translates to:
  /// **'Série: {score}'**
  String streakLabel(int score);

  /// No description provided for @questionPromptTwo.
  ///
  /// In cs, this message translates to:
  /// **'Vede trasa správně na východ?'**
  String get questionPromptTwo;

  /// No description provided for @questionHint.
  ///
  /// In cs, this message translates to:
  /// **'Od západu na východ,\nbez skoku mezi nížinou a horami.'**
  String get questionHint;

  /// No description provided for @gameHowToPlayOpen.
  ///
  /// In cs, this message translates to:
  /// **'Otevřít Jak hrát'**
  String get gameHowToPlayOpen;

  /// No description provided for @questionPromptThree.
  ///
  /// In cs, this message translates to:
  /// **'Je prostřední lokace správně?'**
  String get questionPromptThree;

  /// No description provided for @answerCorrect.
  ///
  /// In cs, this message translates to:
  /// **'Správně'**
  String get answerCorrect;

  /// No description provided for @answerIncorrect.
  ///
  /// In cs, this message translates to:
  /// **'Špatně'**
  String get answerIncorrect;

  /// No description provided for @resultRight.
  ///
  /// In cs, this message translates to:
  /// **'Trefa! +1 bod'**
  String get resultRight;

  /// No description provided for @resultWrong.
  ///
  /// In cs, this message translates to:
  /// **'Chyba – série končí'**
  String get resultWrong;

  /// No description provided for @resultWrongLifeLeft.
  ///
  /// In cs, this message translates to:
  /// **'Chyba – zbývá {lives, plural, =1{1 život} few{{lives} životy} other{{lives} životů}}'**
  String resultWrongLifeLeft(int lives);

  /// No description provided for @resultTimeoutLifeLeft.
  ///
  /// In cs, this message translates to:
  /// **'Vypršel čas – zbývá ještě život'**
  String get resultTimeoutLifeLeft;

  /// No description provided for @rowWasValid.
  ///
  /// In cs, this message translates to:
  /// **'Řada byla seřazená správně.'**
  String get rowWasValid;

  /// No description provided for @rowWasInvalid.
  ///
  /// In cs, this message translates to:
  /// **'Řada byla seřazená špatně.'**
  String get rowWasInvalid;

  /// No description provided for @transitionCards.
  ///
  /// In cs, this message translates to:
  /// **'{from}. → {to}. karta'**
  String transitionCards(int from, int to);

  /// No description provided for @transitionValid.
  ///
  /// In cs, this message translates to:
  /// **'Z{fromZone} → Z{toZone}, V{fromElevation} → V{toElevation}: obě pravidla platí.'**
  String transitionValid(
    int fromZone,
    int toZone,
    int fromElevation,
    int toElevation,
  );

  /// No description provided for @zoneBackwards.
  ///
  /// In cs, this message translates to:
  /// **'Z{fromZone} → Z{toZone}: zpátky na západ se jít nesmí.'**
  String zoneBackwards(int fromZone, int toZone);

  /// No description provided for @elevationJump.
  ///
  /// In cs, this message translates to:
  /// **'V{fromElevation} → V{toElevation}: skok o dvě výšková pásma není povolen.'**
  String elevationJump(int fromElevation, int toElevation);

  /// No description provided for @transitionOkShort.
  ///
  /// In cs, this message translates to:
  /// **'v pořádku'**
  String get transitionOkShort;

  /// No description provided for @transitionBadShort.
  ///
  /// In cs, this message translates to:
  /// **'porušení pravidla'**
  String get transitionBadShort;

  /// No description provided for @nextChallenge.
  ///
  /// In cs, this message translates to:
  /// **'Další'**
  String get nextChallenge;

  /// No description provided for @showGameOver.
  ///
  /// In cs, this message translates to:
  /// **'Zobrazit výsledek'**
  String get showGameOver;

  /// No description provided for @mapTitle.
  ///
  /// In cs, this message translates to:
  /// **'Mapa posuzovaných míst'**
  String get mapTitle;

  /// No description provided for @mapHint.
  ///
  /// In cs, this message translates to:
  /// **'Klepnutím na kraj zobrazíš jeho název a zónu.'**
  String get mapHint;

  /// No description provided for @mapRegionInfo.
  ///
  /// In cs, this message translates to:
  /// **'{region} – Z{zone} {zoneName}'**
  String mapRegionInfo(String region, int zone, String zoneName);

  /// No description provided for @mapSemantics.
  ///
  /// In cs, this message translates to:
  /// **'Mapa Česka s vyznačenými místy z této výzvy'**
  String get mapSemantics;

  /// No description provided for @cardRegion.
  ///
  /// In cs, this message translates to:
  /// **'Kraj: {region}'**
  String cardRegion(String region);

  /// No description provided for @elevationMeters.
  ///
  /// In cs, this message translates to:
  /// **'{meters} m n. m.'**
  String elevationMeters(int meters);

  /// No description provided for @cardSemantics.
  ///
  /// In cs, this message translates to:
  /// **'Karta {position}: {name}'**
  String cardSemantics(int position, String name);

  /// No description provided for @zone1.
  ///
  /// In cs, this message translates to:
  /// **'Západní brána'**
  String get zone1;

  /// No description provided for @zone2.
  ///
  /// In cs, this message translates to:
  /// **'Srdce Čech'**
  String get zone2;

  /// No description provided for @zone3.
  ///
  /// In cs, this message translates to:
  /// **'Českomoravská osa'**
  String get zone3;

  /// No description provided for @zone4.
  ///
  /// In cs, this message translates to:
  /// **'Moravská brána'**
  String get zone4;

  /// No description provided for @elevation1.
  ///
  /// In cs, this message translates to:
  /// **'do ~500 m'**
  String get elevation1;

  /// No description provided for @elevation2.
  ///
  /// In cs, this message translates to:
  /// **'~500–1 000 m'**
  String get elevation2;

  /// No description provided for @elevation3.
  ///
  /// In cs, this message translates to:
  /// **'nad ~1 000 m'**
  String get elevation3;

  /// No description provided for @typeNature.
  ///
  /// In cs, this message translates to:
  /// **'Přírodní'**
  String get typeNature;

  /// No description provided for @typeHistorical.
  ///
  /// In cs, this message translates to:
  /// **'Historická'**
  String get typeHistorical;

  /// No description provided for @typeTechnical.
  ///
  /// In cs, this message translates to:
  /// **'Technická'**
  String get typeTechnical;

  /// No description provided for @typeCity.
  ///
  /// In cs, this message translates to:
  /// **'Město'**
  String get typeCity;

  /// No description provided for @zonesLegend.
  ///
  /// In cs, this message translates to:
  /// **'Zóny'**
  String get zonesLegend;

  /// No description provided for @gameOverTitle.
  ///
  /// In cs, this message translates to:
  /// **'Konec hry'**
  String get gameOverTitle;

  /// No description provided for @gameOverScore.
  ///
  /// In cs, this message translates to:
  /// **'{score, plural, =1{Série: 1 bod} few{Série: {score} body} other{Série: {score} bodů}}'**
  String gameOverScore(int score);

  /// No description provided for @newRecord.
  ///
  /// In cs, this message translates to:
  /// **'Nový osobní rekord!'**
  String get newRecord;

  /// No description provided for @playAgain.
  ///
  /// In cs, this message translates to:
  /// **'Hrát znovu'**
  String get playAgain;

  /// No description provided for @backToMenu.
  ///
  /// In cs, this message translates to:
  /// **'Menu'**
  String get backToMenu;

  /// No description provided for @share.
  ///
  /// In cs, this message translates to:
  /// **'Sdílet výsledek'**
  String get share;

  /// No description provided for @shareText.
  ///
  /// In cs, this message translates to:
  /// **'Moje série v Locardu: {score}. Zkus ji překonat! {url}'**
  String shareText(int score, String url);

  /// No description provided for @shareRecordText.
  ///
  /// In cs, this message translates to:
  /// **'Nový osobní rekord v Locardu: {score}! Zkus ho překonat! {url}'**
  String shareRecordText(int score, String url);

  /// No description provided for @shareCopied.
  ///
  /// In cs, this message translates to:
  /// **'Výsledek je zkopírovaný ve schránce.'**
  String get shareCopied;

  /// No description provided for @shareDownload.
  ///
  /// In cs, this message translates to:
  /// **'Stáhnout obrázek'**
  String get shareDownload;

  /// No description provided for @shareCopy.
  ///
  /// In cs, this message translates to:
  /// **'Kopírovat výsledek'**
  String get shareCopy;

  /// No description provided for @shareFacebook.
  ///
  /// In cs, this message translates to:
  /// **'Facebook'**
  String get shareFacebook;

  /// No description provided for @shareX.
  ///
  /// In cs, this message translates to:
  /// **'X'**
  String get shareX;

  /// No description provided for @shareDownloaded.
  ///
  /// In cs, this message translates to:
  /// **'Obrázek výsledku je stažený.'**
  String get shareDownloaded;

  /// No description provided for @shareCardHeadline.
  ///
  /// In cs, this message translates to:
  /// **'Moje série v Locardu'**
  String get shareCardHeadline;

  /// No description provided for @timeExpired.
  ///
  /// In cs, this message translates to:
  /// **'Vypršel čas'**
  String get timeExpired;

  /// No description provided for @roundTimerSemantics.
  ///
  /// In cs, this message translates to:
  /// **'Zbývá {seconds} sekund'**
  String roundTimerSemantics(int seconds);

  /// No description provided for @livesSemantics.
  ///
  /// In cs, this message translates to:
  /// **'Zbývá {lives} z {maxLives} životů'**
  String livesSemantics(int lives, int maxLives);

  /// No description provided for @emailCaptureHeadline.
  ///
  /// In cs, this message translates to:
  /// **'Navštiv tato místa osobně – přijmi první turistickou výzvu!'**
  String get emailCaptureHeadline;

  /// No description provided for @emailFieldLabel.
  ///
  /// In cs, this message translates to:
  /// **'Zadej e-mail'**
  String get emailFieldLabel;

  /// No description provided for @emailInvalid.
  ///
  /// In cs, this message translates to:
  /// **'Zadej platnou e-mailovou adresu.'**
  String get emailInvalid;

  /// No description provided for @emailConsentBeforeLink.
  ///
  /// In cs, this message translates to:
  /// **'Souhlasím se zasláním turistické výzvy zdarma a marketingových e-mailů od Limitless Dreams s.r.o. (IČO 22512195). Podrobnosti najdeš v dokumentu '**
  String get emailConsentBeforeLink;

  /// No description provided for @emailPrivacyLinkLabel.
  ///
  /// In cs, this message translates to:
  /// **'Zásady ochrany osobních údajů'**
  String get emailPrivacyLinkLabel;

  /// No description provided for @emailConsentAfterLink.
  ///
  /// In cs, this message translates to:
  /// **'.'**
  String get emailConsentAfterLink;

  /// No description provided for @emailDoubleOptInNote.
  ///
  /// In cs, this message translates to:
  /// **'Na zadanou adresu přijde potvrzovací e-mail (double opt-in). Souhlas můžeš kdykoli odvolat.'**
  String get emailDoubleOptInNote;

  /// No description provided for @emailSubmit.
  ///
  /// In cs, this message translates to:
  /// **'Odeslat'**
  String get emailSubmit;

  /// No description provided for @emailSuccess.
  ///
  /// In cs, this message translates to:
  /// **'Hotovo! Mrkni do e-mailu a potvrď přihlášení.'**
  String get emailSuccess;

  /// No description provided for @emailErrorGeneric.
  ///
  /// In cs, this message translates to:
  /// **'Odeslání se nepovedlo. Zkus to prosím znovu.'**
  String get emailErrorGeneric;

  /// No description provided for @emailErrorNotConfigured.
  ///
  /// In cs, this message translates to:
  /// **'Odběr zatím není napojený. Zkus to prosím později.'**
  String get emailErrorNotConfigured;

  /// No description provided for @emailSkipPlayAgain.
  ///
  /// In cs, this message translates to:
  /// **'Přeskočit a hrát znovu'**
  String get emailSkipPlayAgain;

  /// No description provided for @emailSkipMenu.
  ///
  /// In cs, this message translates to:
  /// **'Přeskočit a jít do menu'**
  String get emailSkipMenu;

  /// No description provided for @emailContinueMenu.
  ///
  /// In cs, this message translates to:
  /// **'Do menu'**
  String get emailContinueMenu;

  /// No description provided for @leaderboardSoon.
  ///
  /// In cs, this message translates to:
  /// **'Žebříček s přihlášením připravujeme.'**
  String get leaderboardSoon;

  /// No description provided for @howToPlayTitle.
  ///
  /// In cs, this message translates to:
  /// **'Jak hrát'**
  String get howToPlayTitle;

  /// No description provided for @howToIntro.
  ///
  /// In cs, this message translates to:
  /// **'Uvidíš dvě místa vedle sebe, u tří míst je prostřední dole uprostřed. Rozhodni, jestli by výšlap dodržel obě pravidla. Zóny a výšky se ukážou až po tvé odpovědi.'**
  String get howToIntro;

  /// No description provided for @howToZoneTitle.
  ///
  /// In cs, this message translates to:
  /// **'Pravidlo I – Geografie'**
  String get howToZoneTitle;

  /// No description provided for @howToZone.
  ///
  /// In cs, this message translates to:
  /// **'Česko je rozdělené do 4 zón od západu na východ (Z1–Z4). Další místo musí být ve stejné nebo východnější zóně. Zóny přeskakovat smíš, vracet se na západ ne.'**
  String get howToZone;

  /// No description provided for @howToElevationTitle.
  ///
  /// In cs, this message translates to:
  /// **'Pravidlo II – Výška'**
  String get howToElevationTitle;

  /// No description provided for @howToElevation.
  ///
  /// In cs, this message translates to:
  /// **'Každé místo patří do výškového pásma V1 (do ~500 m), V2 (~500–1 000 m) nebo V3 (nad ~1 000 m). Sousední místa se smí lišit nejvýš o jedno pásmo, skok V1 ↔ V3 je chyba.'**
  String get howToElevation;

  /// No description provided for @howToScoringTitle.
  ///
  /// In cs, this message translates to:
  /// **'Body'**
  String get howToScoringTitle;

  /// No description provided for @howToScoring.
  ///
  /// In cs, this message translates to:
  /// **'Za každé správné rozhodnutí získáš bod. Máš 2 životy. Chyba nebo vypršení 15 sekund stojí 1 život. Druhá ztráta života sérii ukončí. Od série 5 běží na každé kolo 15 sekund. Od 10 bodů se začnou objevovat i trojice karet.'**
  String get howToScoring;

  /// No description provided for @howToMapTitle.
  ///
  /// In cs, this message translates to:
  /// **'Mapa'**
  String get howToMapTitle;

  /// No description provided for @howToMap.
  ///
  /// In cs, this message translates to:
  /// **'Po každém kole se karty otočí a mapa ukáže, kde všechna posuzovaná místa leží.'**
  String get howToMap;

  /// No description provided for @howToExampleTitle.
  ///
  /// In cs, this message translates to:
  /// **'Příklady'**
  String get howToExampleTitle;

  /// No description provided for @howToExampleValid.
  ///
  /// In cs, this message translates to:
  /// **'Z1 V2 → Z3 V3: správně (posun na východ, výška o jedno pásmo).'**
  String get howToExampleValid;

  /// No description provided for @howToExampleInvalid.
  ///
  /// In cs, this message translates to:
  /// **'Z3 V1 → Z2 V1: špatně (návrat na západ).'**
  String get howToExampleInvalid;

  /// No description provided for @howToExampleInvalid2.
  ///
  /// In cs, this message translates to:
  /// **'Z2 V1 → Z2 V3: špatně (skok o dvě výšková pásma).'**
  String get howToExampleInvalid2;

  /// No description provided for @howToPlaceholder.
  ///
  /// In cs, this message translates to:
  /// **'Grafickou podobu návodu dodá autor později.'**
  String get howToPlaceholder;

  /// No description provided for @aboutTitle.
  ///
  /// In cs, this message translates to:
  /// **'O hře'**
  String get aboutTitle;

  /// No description provided for @aboutOrigin.
  ///
  /// In cs, this message translates to:
  /// **'Locardo vzniklo pomocí nástrojů Grok Bot (Grok 4.7), Flutter a Nano Banana 3 jako zkouška připravované deskové hry.'**
  String get aboutOrigin;

  /// No description provided for @aboutAuthor.
  ///
  /// In cs, this message translates to:
  /// **'Autorem je Ondřej Haluza (Limitless Dreams s.r.o.).'**
  String get aboutAuthor;

  /// No description provided for @aboutGraphics.
  ///
  /// In cs, this message translates to:
  /// **'Ilustrace karet vycházejí z vlastních fotografií a z fotografií na Wikipedii / Wikimedia Commons. Podrobný přehled autorů a licencí najdeš na stránce Zdroje a licence.'**
  String get aboutGraphics;

  /// No description provided for @aboutVyslapni.
  ///
  /// In cs, this message translates to:
  /// **'Karetní hra Locardo podporuje projekt Vyšlápni.cz – moderní turistický projekt, který motivuje k pěší turistice i cykloturistice a přináší inspiraci k objevování nových míst.'**
  String get aboutVyslapni;

  /// No description provided for @licensesTitle.
  ///
  /// In cs, this message translates to:
  /// **'Zdroje a licence'**
  String get licensesTitle;

  /// No description provided for @licenseMap.
  ///
  /// In cs, this message translates to:
  /// **'Hranice krajů: Natural Earth (public domain), naturalearthdata.com.'**
  String get licenseMap;

  /// No description provided for @licenseCoordinates.
  ///
  /// In cs, this message translates to:
  /// **'Souřadnice míst: Wikipedie (cs.wikipedia.org).'**
  String get licenseCoordinates;

  /// No description provided for @creditsIllustrationsTitle.
  ///
  /// In cs, this message translates to:
  /// **'Ilustrace karet'**
  String get creditsIllustrationsTitle;

  /// No description provided for @creditsIntro.
  ///
  /// In cs, this message translates to:
  /// **'Ilustrace karet vycházejí z vlastních fotografií Limitless Dreams s.r.o. a ze zdrojových fotografií z Wikimedia Commons / Wikipedie. Zdrojové fotografie byly výtvarně stylizovány a upraveny pomocí nástroje Nano Banana 3. Původní autoři tuto hru neschvalují ani nesponzorují. Upravené ilustrace vytvořené z podkladů pod licencí CC BY-SA jsou dále šířeny pod stejnou licencí CC BY-SA, jak je uvedeno u jednotlivých karet.'**
  String get creditsIntro;

  /// No description provided for @creditsSearchHint.
  ///
  /// In cs, this message translates to:
  /// **'Hledat kartu, místo nebo autora'**
  String get creditsSearchHint;

  /// No description provided for @creditsSearchEmpty.
  ///
  /// In cs, this message translates to:
  /// **'Žádná karta neodpovídá hledání.'**
  String get creditsSearchEmpty;

  /// No description provided for @creditsNoticesLink.
  ///
  /// In cs, this message translates to:
  /// **'Licence softwaru třetích stran: NOTICES.txt'**
  String get creditsNoticesLink;

  /// No description provided for @creditsSourceCommons.
  ///
  /// In cs, this message translates to:
  /// **'Wikimedia Commons'**
  String get creditsSourceCommons;

  /// No description provided for @creditsOwnPhoto.
  ///
  /// In cs, this message translates to:
  /// **'vlastní fotografie © Limitless Dreams s.r.o.'**
  String get creditsOwnPhoto;

  /// No description provided for @creditsPhotoLabel.
  ///
  /// In cs, this message translates to:
  /// **'foto:'**
  String get creditsPhotoLabel;

  /// No description provided for @creditsLicenseLabel.
  ///
  /// In cs, this message translates to:
  /// **'licence'**
  String get creditsLicenseLabel;

  /// No description provided for @creditsAdapted.
  ///
  /// In cs, this message translates to:
  /// **'Upraveno (stylizace, Nano Banana 3).'**
  String get creditsAdapted;

  /// No description provided for @creditsAdaptedShareAlike.
  ///
  /// In cs, this message translates to:
  /// **'Upraveno (stylizace, Nano Banana 3), šířeno pod'**
  String get creditsAdaptedShareAlike;

  /// No description provided for @creditsPublicDomain.
  ///
  /// In cs, this message translates to:
  /// **'Volné dílo'**
  String get creditsPublicDomain;

  /// No description provided for @creditsAuthorCommons.
  ///
  /// In cs, this message translates to:
  /// **'autor z Wikimedia Commons'**
  String get creditsAuthorCommons;

  /// No description provided for @cardDetailHint.
  ///
  /// In cs, this message translates to:
  /// **'Zobrazit detail karty'**
  String get cardDetailHint;

  /// No description provided for @cardDetailClose.
  ///
  /// In cs, this message translates to:
  /// **'Zavřít'**
  String get cardDetailClose;

  /// No description provided for @cardFaceFront.
  ///
  /// In cs, this message translates to:
  /// **'Líc'**
  String get cardFaceFront;

  /// No description provided for @cardFaceBack.
  ///
  /// In cs, this message translates to:
  /// **'Rub'**
  String get cardFaceBack;

  /// No description provided for @cardFactTitle.
  ///
  /// In cs, this message translates to:
  /// **'Zajímavost'**
  String get cardFactTitle;

  /// No description provided for @cardWiki.
  ///
  /// In cs, this message translates to:
  /// **'Wikipedia'**
  String get cardWiki;

  /// No description provided for @dataErrorTitle.
  ///
  /// In cs, this message translates to:
  /// **'Data karet nejsou platná'**
  String get dataErrorTitle;

  /// No description provided for @imageMissing.
  ///
  /// In cs, this message translates to:
  /// **'Obrázek není k dispozici'**
  String get imageMissing;

  /// No description provided for @menuSupport.
  ///
  /// In cs, this message translates to:
  /// **'Podpořit'**
  String get menuSupport;

  /// No description provided for @homeTooltip.
  ///
  /// In cs, this message translates to:
  /// **'Domů'**
  String get homeTooltip;

  /// No description provided for @footerPrivacy.
  ///
  /// In cs, this message translates to:
  /// **'Ochrana osobních údajů'**
  String get footerPrivacy;

  /// No description provided for @howToCard1Title.
  ///
  /// In cs, this message translates to:
  /// **'Cíl hry a průběh kola'**
  String get howToCard1Title;

  /// No description provided for @howToCard1Goal.
  ///
  /// In cs, this message translates to:
  /// **'Locardo tě zve na výšlap napříč Českem. Posuzuješ, jestli jsou místa seřazená jako platná trasa od západu na východ, bez náhlých skoků ve výšce. Cílem je udržet co nejdelší sérii správných odpovědí.'**
  String get howToCard1Goal;

  /// No description provided for @howToCard1FlowTitle.
  ///
  /// In cs, this message translates to:
  /// **'Jak probíhá kolo'**
  String get howToCard1FlowTitle;

  /// No description provided for @howToCard1Flow.
  ///
  /// In cs, this message translates to:
  /// **'Začínáš dvojicí karet a otázkou „Vede trasa správně na východ?“. Od série 10 přichází pyramida tří karet a otázka „Je prostřední lokace správně?“. Klepnutím libovolnou kartu přiblížíš. Po odhalení se na rubu dozvíš zónu, výšku a krátkou zajímavost.'**
  String get howToCard1Flow;

  /// No description provided for @howToCard2Title.
  ///
  /// In cs, this message translates to:
  /// **'Kódy na rubu karty'**
  String get howToCard2Title;

  /// No description provided for @howToZonesHeading.
  ///
  /// In cs, this message translates to:
  /// **'Geografické zóny Z1–Z4'**
  String get howToZonesHeading;

  /// No description provided for @howToElevHeading.
  ///
  /// In cs, this message translates to:
  /// **'Výšková pásma V1–V3'**
  String get howToElevHeading;

  /// No description provided for @howToZone1Regions.
  ///
  /// In cs, this message translates to:
  /// **'Karlovarský, Plzeňský, Ústecký kraj'**
  String get howToZone1Regions;

  /// No description provided for @howToZone2Regions.
  ///
  /// In cs, this message translates to:
  /// **'Praha, Středočeský, Jihočeský, Liberecký kraj'**
  String get howToZone2Regions;

  /// No description provided for @howToZone3Regions.
  ///
  /// In cs, this message translates to:
  /// **'Královéhradecký, Pardubický, Vysočina, Jihomoravský kraj'**
  String get howToZone3Regions;

  /// No description provided for @howToZone4Regions.
  ///
  /// In cs, this message translates to:
  /// **'Olomoucký, Zlínský, Moravskoslezský kraj'**
  String get howToZone4Regions;

  /// No description provided for @howToWest.
  ///
  /// In cs, this message translates to:
  /// **'ZÁPAD'**
  String get howToWest;

  /// No description provided for @howToEast.
  ///
  /// In cs, this message translates to:
  /// **'VÝCHOD'**
  String get howToEast;

  /// No description provided for @howToV3.
  ///
  /// In cs, this message translates to:
  /// **'hornatiny a hřebenové trasy, nad ~1 000 m'**
  String get howToV3;

  /// No description provided for @howToV2.
  ///
  /// In cs, this message translates to:
  /// **'vrchoviny a podhůří, ~500–1 000 m'**
  String get howToV2;

  /// No description provided for @howToV1.
  ///
  /// In cs, this message translates to:
  /// **'nížiny a pahorkatiny, do ~500 m'**
  String get howToV1;

  /// No description provided for @howToMeters500.
  ///
  /// In cs, this message translates to:
  /// **'500 m'**
  String get howToMeters500;

  /// No description provided for @howToMeters1000.
  ///
  /// In cs, this message translates to:
  /// **'1 000 m'**
  String get howToMeters1000;

  /// No description provided for @howToCard2ExamplesHeading.
  ///
  /// In cs, this message translates to:
  /// **'Příklady spojení'**
  String get howToCard2ExamplesHeading;

  /// No description provided for @howToCard2CorrectReason.
  ///
  /// In cs, this message translates to:
  /// **'Z1 → Z3: postup na východ, výška o 1 pásmo'**
  String get howToCard2CorrectReason;

  /// No description provided for @howToCard2IncorrectReason.
  ///
  /// In cs, this message translates to:
  /// **'Z4 → Z2: vracíš se na západ'**
  String get howToCard2IncorrectReason;

  /// No description provided for @howToCard3Title.
  ///
  /// In cs, this message translates to:
  /// **'Správné spojení'**
  String get howToCard3Title;

  /// No description provided for @howToCond1Title.
  ///
  /// In cs, this message translates to:
  /// **'Podmínka I · Geografický směr (západ → východ)'**
  String get howToCond1Title;

  /// No description provided for @howToCond1Pill.
  ///
  /// In cs, this message translates to:
  /// **'Z pravé karty ≥ Z levé karty'**
  String get howToCond1Pill;

  /// No description provided for @howToCond1Body.
  ///
  /// In cs, this message translates to:
  /// **'Trasa může stagnovat nebo postupovat vpřed; zpátečka je zakázána.'**
  String get howToCond1Body;

  /// No description provided for @howToExForward.
  ///
  /// In cs, this message translates to:
  /// **'postup vpřed'**
  String get howToExForward;

  /// No description provided for @howToExSkip.
  ///
  /// In cs, this message translates to:
  /// **'přeskok je povolen'**
  String get howToExSkip;

  /// No description provided for @howToExBack.
  ///
  /// In cs, this message translates to:
  /// **'pokles = chyba'**
  String get howToExBack;

  /// No description provided for @howToCond2Title.
  ///
  /// In cs, this message translates to:
  /// **'Podmínka II · Výšková plynulost (pohyb v terénu)'**
  String get howToCond2Title;

  /// No description provided for @howToCond2Pill.
  ///
  /// In cs, this message translates to:
  /// **'rozdíl V kódů ≤ 1'**
  String get howToCond2Pill;

  /// No description provided for @howToCond2Body.
  ///
  /// In cs, this message translates to:
  /// **'Stoupat, klesat i stagnovat smíte — skok o dvě pásma ne.'**
  String get howToCond2Body;

  /// No description provided for @howToExUp.
  ///
  /// In cs, this message translates to:
  /// **'stoupání o 1 pásmo'**
  String get howToExUp;

  /// No description provided for @howToExDown.
  ///
  /// In cs, this message translates to:
  /// **'klesání o 1 pásmo'**
  String get howToExDown;

  /// No description provided for @howToExJump.
  ///
  /// In cs, this message translates to:
  /// **'skok o 2 = chyba'**
  String get howToExJump;

  /// No description provided for @howToBothRules.
  ///
  /// In cs, this message translates to:
  /// **'Obě podmínky musí platit současně.'**
  String get howToBothRules;

  /// No description provided for @howToPage.
  ///
  /// In cs, this message translates to:
  /// **'{current} / {total}'**
  String howToPage(int current, int total);

  /// No description provided for @howToPrev.
  ///
  /// In cs, this message translates to:
  /// **'Předchozí karta'**
  String get howToPrev;

  /// No description provided for @howToNext.
  ///
  /// In cs, this message translates to:
  /// **'Další karta'**
  String get howToNext;

  /// No description provided for @cookieBannerText.
  ///
  /// In cs, this message translates to:
  /// **'Ke zlepšování hry používáme analytické cookies (Google Analytics).'**
  String get cookieBannerText;

  /// No description provided for @cookieBannerPrivacyLink.
  ///
  /// In cs, this message translates to:
  /// **'Ochrana osobních údajů'**
  String get cookieBannerPrivacyLink;

  /// No description provided for @cookieBannerAccept.
  ///
  /// In cs, this message translates to:
  /// **'Přijmout'**
  String get cookieBannerAccept;

  /// No description provided for @cookieBannerReject.
  ///
  /// In cs, this message translates to:
  /// **'Odmítnout'**
  String get cookieBannerReject;

  /// No description provided for @creditsCookieSettingsLink.
  ///
  /// In cs, this message translates to:
  /// **'Nastavení cookies'**
  String get creditsCookieSettingsLink;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['cs', 'de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

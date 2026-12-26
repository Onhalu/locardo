# Locardo

Webová karetní hra ve Flutteru podle deskové hry *Karetní výšlap*. Hráč vidí 2–3 místa a rozhoduje, jestli jsou zleva doprava seřazená podle pravidel (geografie Z1–Z4 a výška V1–V3). Po každém kole se karty otočí a mapa ukáže všechna posuzovaná místa.

Pravidla a zadání: [`instruction.md`](instruction.md), původní zadání: [`Zadani-Locardo.md`](Zadani-Locardo.md).

## Spuštění lokálně

Potřebuješ [Flutter](https://docs.flutter.dev/get-started/install) stabilní verze 3.50 nebo novější a Chrome.

```bash
flutter pub get

flutter run -d chrome
```

Bez Chromu jde hra spustit jako webový server a otevřít v libovolném prohlížeči:

```bash
flutter run -d web-server --web-port 8080
# nebo produkční build:
flutter build web && python3 -m http.server 8080 --directory build/web
```

Ilustrace všech 100 karet jsou součástí repozitáře v `assets/cards/` (`c001.webp` … `c100.webp`), hra je tedy načítá lokálně. Skript `tool/fetch_card_images.dart` je jen pomocný a za běžných okolností ho spouštět nemusíš.

## Testy a kontrola dat

```bash
flutter analyze
flutter test                      # pravidla, generátor (simulace 10 000 výzev), data, widgety
dart run tool/validate_cards.dart # validace karet + přesné počty správných dvojic a trojic
```

## Nasazení

Každý push do `main` (nebo ruční spuštění) pustí workflow [`deploy-wedos.yml`](.github/workflows/deploy-wedos.yml). Workflow spustí testy, sestaví web a přes FTPS ho nahraje na WEDOS do `domains/locardo.limitlessdreams.cz/`. Potřebuje GitHub secrets `WEDOS_FTP_HOST`, `WEDOS_FTP_USER` a `WEDOS_FTP_PASSWORD`. Směrování adres jako `/play` zajišťuje `web/.htaccess`.

## Struktura

```
karetni_vyslap_karty.json   data 100 karet (zdroj pravdy, dodává autor)
assets/cards/               ilustrace 100 karet (c001.webp … c100.webp)
assets/data/                souřadnice míst, hranice krajů pro mapu a atribuce ilustrací
lib/domain/                 pravidla (isValidSequence), generátor výzev, modely
lib/data/                   načtení a validace dat
lib/features/               obrazovky: menu, hra, mapa, návod, o hře, zdroje a licence
lib/l10n/                   překlady cs / de / en (ARB)
tool/                       skripty: stažení a příprava obrázků, validace dat, generování NOTICES.txt
web/                        statické soubory webu: .htaccess, manifest, robots.txt, sitemap.xml, sdílení na Facebook
test/                       unit a widget testy
```

Parametry obtížnosti (od kolika bodů trojice, podíl správných výzev apod.) jsou v `lib/core/game_config.dart`.

## Zdroje dat

- Hranice krajů: [Natural Earth](https://www.naturalearthdata.com/) 1:10m Admin 1 (public domain), zjednodušeno.
- Souřadnice míst: Wikipedie (cs.wikipedia.org), u Baťova kanálu ručně zvolený bod.
- Ilustrace karet: vlastní fotografie Limitless Dreams s.r.o. a zdrojové fotografie z Wikimedia Commons / Wikipedie; atribuce je v `assets/data/card_attributions.json`.
- Licence Flutteru a balíčků pro web: `web/NOTICES.txt`.

## Zdroje a licence

Obrazovka **Zdroje a licence** (`/credits`) vypisuje u každé ze 100 karet autora zdrojové fotografie, odkaz na zdroj a licenci. Data bere z [`assets/data/card_attributions.json`](assets/data/card_attributions.json). Podrobnosti k licencím assetů jsou v [`ASSET_LICENSES.md`](ASSET_LICENSES.md).

Licence Flutteru a použitých balíčků jsou ve statickém souboru [`web/NOTICES.txt`](web/NOTICES.txt), na který vede nenápadný odkaz v patičce obrazovky Zdroje a licence. Soubor generuje skript `tool/generate_notices.py` z Flutter SDK a `pubspec.lock`:

```bash
python3 tool/generate_notices.py
```

## Sdílení na Facebook

Náhled při sdílení výsledku na Facebooku zajišťují PHP skripty ve `web/`, které se nasazují spolu s webem:

- [`web/share.php`](web/share.php) vrací HTML s Open Graph metadaty podle parametrů výsledku (skóre, nejlepší série, jazyk) a návštěvníkovi ukáže výsledek s tlačítkem do hry.
- [`web/og-image.php`](web/og-image.php) vykreslí obrázek náhledu s výsledkem; když to nejde, použije výchozí `web/og-default.png`.
- Společné funkce jsou ve `web/og.php`.

## Přihlášení k odběru (SmartEmailing)

Formulář pro přihlášení k odběru posílá data do veřejného webového formuláře SmartEmailing (seznam **Locardo**, ID 101). Nastavení je v [`lib/services/smart_emailing_config.dart`](lib/services/smart_emailing_config.dart) a dá se přepsat přes `--dart-define` (např. `LOCARDO_SMARTEMAILING_FORM_ACTION`). Do klientského kódu nikdy nedávej API klíče SmartEmailingu – web běží v prohlížeči a každý by je mohl přečíst.

# Locardo

Webová karetní hra ve Flutteru podle deskové hry *Karetní výšlap*. Hráč vidí 2–3 místa a rozhoduje, jestli jsou zleva doprava seřazená podle pravidel (geografie Z1–Z4 a výška V1–V3). Po každém kole se karty otočí a mapa ukáže všechna posuzovaná místa.

Pravidla a zadání: [`instruction.md`](instruction.md), původní zadání: [`Zadani-Locardo.md`](Zadani-Locardo.md).

## Spuštění lokálně

Potřebuješ [Flutter](https://docs.flutter.dev/get-started/install) stabilní verze 3.50 nebo novější a Chrome.

```bash
flutter pub get

# volitelné: stáhne ilustrace karet do assets/cards/ (hra pak běží i offline)
dart run tool/fetch_card_images.dart

flutter run -d chrome
```

Bez Chromu jde hra spustit jako webový server a otevřít v libovolném prohlížeči:

```bash
flutter run -d web-server --web-port 8080
# nebo produkční build:
flutter build web && python3 -m http.server 8080 --directory build/web
```

Ilustrace karet nejsou v repozitáři, dokud nejsou ověřené jejich licence. Pokud je nestáhneš skriptem, hra je načítá z `obrazek_url` v datech karet.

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
assets/data/                souřadnice míst a hranice krajů pro mapu
lib/domain/                 pravidla (isValidSequence), generátor výzev, modely
lib/data/                   načtení a validace dat
lib/features/               obrazovky: menu, hra, mapa, návod, o hře, zdroje a licence
lib/l10n/                   překlady cs / de / en (ARB)
tool/                       skripty: stažení obrázků, validace dat
test/                       unit a widget testy
```

Parametry obtížnosti (od kolika bodů trojice, podíl správných výzev apod.) jsou v `lib/core/game_config.dart`.

## Zdroje dat

- Hranice krajů: [Natural Earth](https://www.naturalearthdata.com/) 1:10m Admin 1 (public domain), zjednodušeno.
- Souřadnice míst: Wikipedie (cs.wikipedia.org), u Baťova kanálu ručně zvolený bod.
- Ilustrace karet: vlastní fotografie Limitless Dreams s.r.o. a zdrojové fotografie z Wikimedia Commons / Wikipedie; atribuce je v `assets/data/card_attributions.json`.
- Licence Flutteru a balíčků pro web: `web/NOTICES.txt`.

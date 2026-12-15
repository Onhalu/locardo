# Zadání: Locardo (Flutter / Dart)

## 1. Shrnutí

Mobilní (a případně webová) hra ve Flutteru, která převádí pravidla deskové hry *Karetní výšlap* do zjednodušené jednohráčové podoby.

Hráči se zobrazí **2 nebo 3 místa vedle sebe** (ze 100 karet). Má rozhodnout, jestli jsou ve **správném pořadí zleva doprava** podle pravidel (geografie Z1–Z4, výška V1–V3). Kódy Z a V jsou skryté a odhalí se **až po rozhodnutí**. Za každé správné rozhodnutí hráč získá 1 bod. Série končí prvním špatným rozhodnutím. Skóre = délka série. Výsledky jdou do žebříčku pro přihlášené hráče.

### Mimo rozsah MVP
Multiplayer, akce A/B/C z deskové hry, push your luck, bodování sad, tahy a kola.

---

## 2. Pravidla použitá v aplikaci

Řada karet (zleva doprava) je **správná**, pokud platí pro **každou dvojici sousedních karet** (levá → pravá) obě podmínky zároveň:

| Podmínka | Pravidlo |
|---|---|
| I – Geografie | `Z(pravá) ≥ Z(levá)` (zpátky na západ nelze, stagnace a přeskoky ano) |
| II – Výška | `abs(V(pravá) − V(levá)) ≤ 1` (skok V1↔V3 je chyba) |

Pro 3 karty musí platit obě podmínky pro dvojici 1→2 **i** 2→3. Jinak je řada „špatně".

**Kódy** (skryté na rubu karty):
- Z1 Západní brána (Karlovarský, Plzeňský, Ústecký)
- Z2 Srdce Čech (Praha, Středočeský, Jihočeský, Liberecký)
- Z3 Rozvodí a Vysočina (Královéhradecký, Pardubický, Vysočina, Jihomoravský)
- Z4 Moravská brána (Olomoucký, Zlínský, Moravskoslezský)
- V1 do ~500 m, V2 ~500–1 000 m, V3 nad ~1 000 m

Typ lokace (Přírodní / Historická / Technická / Město) se zobrazuje jen jako ikona na líci. Hru neovlivňuje.

---

## 3. Herní smyčka a UX

1. Hráč spustí hru (bez přihlášení lze hrát vždy, přihlášení je potřeba jen pro zápis do žebříčku).
2. Zobrazí se výzva: 2 nebo 3 karty vedle sebe (líc: ilustrace, název, ikona typu).
3. Dvě tlačítka: **„Správně"** a **„Špatně"**. Volitelně časový limit (např. 20 s, vypršení = špatně). Rozhodnout v zadání před implementací.
4. Po rozhodnutí se karty animovaně otočí a ukážou kódy Z a V pod každou kartou.
5. Vyhodnocení: zelená / červená, plus **vysvětlení**, např. „Z3 → Z2: zpátečka na západ je zakázána" nebo „V1 → V3: skok o 2 pásma".
6. **Správně** → +1 bod, tlačítko „Další" (nebo automatický postup po 2 s). **Špatně** → konec série, obrazovka *Game Over*.
7. Game Over: skóre, osobní rekord, tlačítka „Hrát znovu", „Zobrazit žebříček", „Uložit do žebříčku" (vyžádá přihlášení), odkaz na podporu (viz bod 8).
8. Obtížnost: série 0–9 body = 2 karty, od 10 bodů míchat 2 a 3 karty (např. 50/50). Parametry musí jít měnit v konfiguraci.

Doplňky: nápověda / „Jak se hraje" (krátký tutoriál s příkladem), zvuk a vibrace (lze vypnout), světlý / tmavý režim, čeština jako výchozí jazyk (připravit lokalizaci `intl`/ARB).

---

## 4. Karty: data a grafika

### 4.1 Datový model

Soubor `cards.json` (verzovaný, `version` + `updatedAt`):

```json
{
  "version": 1,
  "cards": [
    {
      "id": "c001",
      "name": "Hrad Loket",
      "type": "historical",
      "z": 1,
      "v": 1,
      "image": "cards/c001.webp"
    }
  ]
}
```

- `type`: `nature | historical | technical | city`
- `z`: 1–4, `v`: 1–3
- Validace při buildu: přesně 100 unikátních `id`, všechna pole vyplněna, soubor obrázku existuje.

### 4.2 Grafika a Canva

Canva nemá vhodný způsob, jak za běhu číst grafiku přímo do aplikace. Postup:

1. Z Canvy exportovat **každou kartu jako samostatný obrázek** (PNG, poté převést na **WebP**, cca 600×800 px, <100 kB). Sjednotit pojmenování `c001.webp` … `c100.webp`. Jde použít hromadný export z Canvy (stránky designu → soubory).
2. **MVP:** obrázky přibalit do aplikace (`assets/cards/`). 100 × ~80 kB ≈ 8 MB, funguje offline a je to nejjednodušší.
3. **Později:** obrázky + `cards.json` na CDN / úložišti (Firebase Storage nebo Supabase Storage), v aplikaci cache (`cached_network_image`), aby šlo přidávat karty bez nové verze aplikace.
4. Rub karty (kódy Z/V) se v aplikaci **nevykresluje z Canvy**, ale generuje ho Flutter z dat (štítky, barvy, ikony). Stačí jedna sdílená grafika rubu.
5. **Licence:** ověřit, že použité prvky z Canvy (fotky, ilustrace, fonty) smí být součástí komerčně distribuované aplikace. U Canva Free/Pro obsahu to často neplatí bez rozšířené licence. Nejbezpečnější jsou vlastní ilustrace nebo AI/stock s licencí.

---

## 5. Generátor výzev a kombinatorika

### 5.1 Počty kombinací

Při 100 kartách (rozlišujeme pořadí, protože na něm závisí správnost):

| Počet karet | Uspořádané kombinace | Vzorec |
|---|---|---|
| 2 karty | **9 900** | 100 · 99 |
| 3 karty | **970 200** | 100 · 99 · 98 |
| (4 karty, pro rozšíření) | 94 109 400 | 100 · 99 · 98 · 97 |

Počet neuspořádaných výběrů: 4 950 dvojic a 161 700 trojic.

**Kolik z nich je „správně"?** Existuje 12 profilů (4 × Z · 3 × V).
- Dvojice profilů: správných `10 (Z) × 7 (V) = 70` ze 144 → **≈ 48,6 %**
- Trojice profilů: správných `20 (Z) × 17 (V) = 340` z 1 728 → **≈ 19,7 %**

Při rovnoměrném rozložení 100 karet do profilů je tedy správných zhruba **≈ 4 800 dvojic** a **≈ 190 000 trojic**. Přesné číslo závisí na skutečném rozložení Z/V v tvých kartách, takže ho spočítej skriptem nad `cards.json` (viz akceptační kritéria).

**Důsledek:** při náhodném losování by u trojic bylo ~80 % řad špatně a hráč by uhodl jen tipováním „Špatně". Proto nelze losovat naslepo.

### 5.2 Algoritmus generování

1. Zvolit počet karet (2/3) podle obtížnosti.
2. Zvolit s pravděpodobností **50 %**, jestli bude výzva správná, nebo špatná.
3. **Správná:** vygenerovat platnou posloupnost profilů (Z, V) a pro každý vybrat náhodnou nepoužitou kartu s daným profilem.
4. **Špatná:** vzít správnou řadu a vyvolat chybu. Preferovat „skoro správné" (přesně jedno porušení, např. jen jeden V skok), aby nebyly chyby triviální. Případně míchat „blízké" a „zjevné" chyby podle obtížnosti.
5. Nikdy neopakovat kartu v jedné výzvě. Neopakovat stejnou výzvu v rámci jedné série. Omezit opakování stejných karet za sebou.
6. Vyhodnocení vždy počítá čistá funkce `isValidSequence(List<Card>)`, pokrytá unit testy (včetně hranic: Z stagnace, Z přeskok, V1→V3, V3→V1).

---

## 6. Skóre a žebříček

- **Bod:** +1 za každé správné rozhodnutí v sérii. První špatné rozhodnutí sérii ukončí.
- **Výsledek série** = počet bodů. Do žebříčku se ukládá **nejlepší série hráče** (jeden záznam na hráče, aktualizuje se jen při překonání).
- **Žebříčky:** všech dob, týdenní (volitelně), „moje pozice". Zobrazit TOP 100 + pozici přihlášeného hráče.
- **Shoda bodů:** vyšší pozici má ten, kdo skóre dosáhl dřív.
- **Zobrazení:** přezdívka (volená hráčem), **e-mail se nikdy nezobrazuje veřejně**.

### Ochrana proti podvodům
- **MVP:** klient počítá sérii, server (Cloud Function) skóre přijme a základně ověří (rozumný strop, rychlost odesílání, počet pokusů za hodinu).
- **Verze 2:** server vydává výzvy (podepsaný token s `seed` a pořadím) a skóre vyhodnocuje sám z odpovědí. Klient pak nemůže skóre podvrhnout.

---

## 7. Přihlášení, e-mail a marketing

- Přihlášení **e-mailem** (doporučeno passwordless „magic link" / jednorázový kód, bez hesel). Pokud se přidá Google/Apple login, je na iOS povinné i Sign in with Apple.
- Přihlášení se vyžaduje **jen pro žebříček**. Hra bez účtu funguje.
- **E-mail pro marketing – právní nutnosti (EU/ČR, GDPR + zákon č. 480/2004 Sb.):**
  - **Samostatný, nezaškrtnutý checkbox** se souhlasem s marketingovou komunikací (souhlas s podmínkami / založením účtu nesmí být podmínkou souhlasu s marketingem). Uložit důkaz souhlasu (čas, verze textu, způsob).
  - Zásady zpracování osobních údajů, odkaz v aplikaci a při registraci (správce, účel, doba uchování, práva subjektu).
  - **Odhlášení z odběru** v každém e-mailu a v nastavení aplikace.
  - **Smazání účtu a dat přímo v aplikaci** (vyžaduje i Apple/Google).
  - E-maily nepředávat třetím stranám bez právního základu. Marketing posílat přes nástroj s double opt-in (např. MailerLite, Brevo).
  - Aplikace není určena dětem do 15 let (v ČR věková hranice pro souhlas). Přidat potvrzení věku nebo vyloučit cílení na děti.
- Poznámka: nejsem právník, před spuštěním nechat zásady a souhlasy zkontrolovat odborníkem.

---

## 8. Dobrovolná podpora (Buy Me a Coffee)

- Tlačítko / odkaz „Podpořit autora ☕" na obrazovce Game Over, v menu a v „O aplikaci" → otevře `https://buymeacoffee.com/<tvoje-jméno>` v externím prohlížeči (`url_launcher`).
- **Pozor na pravidla obchodů:** Apple (a v některých případech Google Play) omezují odkazy na externí platby uvnitř aplikace. Pro iOS buď odkaz **skrýt** (nechat ho na webové verzi / webu), nebo použít nativní **in-app nákup „spropitné"**. Před odesláním do review pravidla zkontrolovat.
- Na webové verzi a případně na Androidu lze odkaz ponechat. Řízení viditelnosti přes konfiguraci (feature flag).

---

## 9. Technická architektura

| Oblast | Doporučení |
|---|---|
| Framework | Flutter (stabilní kanál), Dart 3, null safety |
| Platformy | Android, iOS, volitelně web |
| Stav | Riverpod (nebo Bloc) |
| Navigace | `go_router` |
| Backend | **Firebase** (Auth – e-mail link, Firestore – žebříček, Cloud Functions – validace skóre, Storage – obrázky později) *nebo* Supabase (Postgres + Auth + Edge Functions) |
| Data karet | `cards.json` + `assets/cards/` (MVP), později vzdáleně s cache |
| Animace otočení karty | `AnimatedBuilder` + `Transform` (3D flip), nebo balíček `flip_card` |
| Lokální data | `shared_preferences` (osobní rekord, nastavení) |
| Lokalizace | `flutter_localizations`, ARB soubory (cs výchozí) |
| Analytika | Firebase Analytics / PostHog (jen se souhlasem, cookie/consent banner na webu) |
| Testy | unit (validace pravidel, generátor), widget testy herní obrazovky |

### Struktura projektu (návrh)
```
lib/
  core/          (téma, konfigurace, lokalizace)
  data/          (cards_repository, leaderboard_repository, auth_repository)
  domain/        (models: GameCard, Challenge; rules: isValidSequence, generator)
  features/
    game/        (obrazovka hry, controller, flip karta)
    leaderboard/
    auth/
    settings/    (zvuk, soukromí, smazání účtu, podpora)
assets/cards/
```

### Datový model žebříčku (Firestore)
`leaderboard/{uid}`: `nickname`, `bestStreak`, `achievedAt`, `updatedAt`
`users/{uid}`: `email`, `marketingConsent` (bool), `consentAt`, `consentTextVersion`, `createdAt`

Bezpečnostní pravidla: uživatel čte/píše jen svůj profil. Žebříček je čitelný pro všechny, zápis jen přes Cloud Function.

---

## 10. Obrazovky

1. Úvod / hlavní menu (Hrát, Žebříček, Jak hrát, Nastavení, Podpořit)
2. Hra (výzva, tlačítka Správně/Špatně, počítadlo série)
3. Odhalení výsledku (otočení karet, vysvětlení)
4. Game Over (skóre, rekord, uložit do žebříčku, hrát znovu)
5. Žebříček (TOP 100, moje pozice)
6. Přihlášení / registrace (e-mail, souhlasy, přezdívka)
7. Nastavení (zvuk, jazyk, odhlásit marketing, smazat účet, zásady soukromí)
8. Jak hrát (tutoriál s příklady)

---

## 11. Akceptační kritéria (MVP)

- [ ] `cards.json` obsahuje 100 platných karet, build selže při chybě.
- [ ] Skript vypíše přesný počet správných/špatných dvojic a trojic nad skutečnými daty.
- [ ] `isValidSequence` pokrytá testy všech hranic pravidel.
- [ ] Generátor dává ~50 % správných výzev pro 2 i 3 karty (ověřeno simulací 10 000 výzev).
- [ ] Hráč vidí kódy Z/V až po rozhodnutí. Před tím nejsou nikde v UI ani v debug výpisu.
- [ ] Špatné rozhodnutí ukončí sérii, správné přidá bod.
- [ ] Zápis do žebříčku jen pro přihlášené, e-mail se nezobrazuje veřejně.
- [ ] Souhlas s marketingem je samostatný a nezaškrtnutý, jde odvolat a účet jde smazat v aplikaci.
- [ ] Odkaz Buy Me a Coffee funguje a je řízen feature flagem.
- [ ] Aplikace běží offline pro hru bez žebříčku.

---

## 12. Otevřené otázky k rozhodnutí

1. Časový limit na rozhodnutí: ano / ne, kolik sekund?
2. Hrát jen na mobilu, nebo i web?
3. Firebase, nebo Supabase?
4. Bude žebříček i týdenní / měsíční?
5. Zobrazovat přezdívku, nebo jméno z účtu?
6. Má se po špatném rozhodnutí nabízet „druhá šance" (např. za zhlédnutí reklamy / spropitné)? Mimo MVP.
7. Mají mít karty v budoucnu i krátký popis místa a kraj, ve kterém leží (edukační vrstva)?

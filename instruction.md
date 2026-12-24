# Locardo – Project Instructions

# 1. Project Overview

## 1.1 About the project

Locardo  is a browser-based, single-player game inspired by an original physical card game of the same name.

The game combines geographical knowledge, orientation and elevation awareness in an interactive card-based experience.

Players are presented with 2 or 3 illustrated location cards arranged horizontally. Their task is to decide whether the cards are arranged in a valid order according to two independent rules:

- Geographic progression from west to east.
- Compatibility of elevation categories between neighboring cards.

The relevant geographic and elevation codes remain hidden until the player submits an answer.

After submitting an answer, the cards are animated and reveal their hidden attributes (the back side of each card). The game then explains why the sequence is correct or incorrect and shows a map of the Czech Republic with all evaluated places of the round.

Players earn one point for each correct answer. Each run starts with 2 lives. A wrong answer or a 15-second timeout (once the streak reaches 5) costs one life. The second lost life ends the current game session.

## 1.2 Project objectives

- Create an intuitive, visually appealing browser game.
- Translate the original physical card game mechanics into a digital experience.
- Provide an educational experience through geographical explanations.
- Encourage replayability through streak-based scoring.
- Implement personal records and competitive leaderboards.
- Allow players to share their achievements.
- Support Czech, German and English.
- Build a maintainable architecture suitable for future expansion.

## 1.3 Target platforms

Initial target:

- Desktop browsers.
- Mobile browsers.
- Tablets.

The application must be responsive and usable without installation.

The initial release is a web application built with Flutter Web.

The architecture should allow future Android and iOS applications without rewriting the game engine.

---

# 2. Technology Stack

The following technologies are the approved baseline for the project.

Do not replace them with alternative frameworks or services without explicit approval.

## 2.1 Main technologies

| Area | Technology | Purpose |
|---|---|---|
| Main language | Dart | Application development |
| Framework | Flutter | Web application and UI |
| Database | Supabase | Persistent data storage |
| Authentication | Supabase Auth | User registration and login |
| Backend logic | Supabase Edge Functions | Server-side operations |
| Email marketing | SmartEmailing | Marketing contacts and campaigns |
| Card data | JSON | Source of card metadata |
| Card graphics | WebP / PNG / SVG as appropriate | Card illustrations and visual assets |
| Localization | Flutter localization / ARB | Czech, German and English |
| Version control | Git | Source code management |
| Repository | GitHub | Remote repository and collaboration |
| Development environment | Cursor | AI-assisted development |
| Testing | Flutter test | Unit and widget tests |
| Deployment | To be decided | Hosting of Flutter Web application |

## 2.2 Flutter and Dart

Flutter with Dart is the mandatory development platform.

Development principles:

- Use the stable Flutter channel.
- Use Dart null safety.
- Enable strict analysis where practical.
- Follow official Flutter and Dart conventions.
- Keep widgets focused and reusable.
- Separate UI from application logic.
- Use responsive layouts.
- Avoid platform-specific dependencies unless necessary.
- Keep the application compatible with Flutter Web.

Do not introduce React, Next.js, Vue or another frontend framework.

## 2.3 Recommended Flutter packages

Evaluate and use appropriate packages where they provide clear benefits.

Recommended starting points:

| Package | Purpose |
|---|---|
| `supabase_flutter` | Supabase integration |
| `flutter_riverpod` | Application state management |
| `go_router` | Navigation and routing |
| `flutter_localizations` | Localization support |
| `intl` | Date, number and localization formatting |
| `shared_preferences` | Local settings and personal records |
| `url_launcher` | External links |
| `share_plus` | Sharing results |
| `flutter_svg` | Rendering SVG assets if needed |

Do not install every package automatically.

Evaluate compatibility with the current Flutter version before adding dependencies.

Keep dependencies to a minimum.

---

# 3. Product Scope

## 3.1 MVP features

The initial version should include:

1. Main menu.
2. Single-player gameplay.
3. Two-card and three-card challenges.
4. Challenge generator.
5. Sequence validation.
6. Correct / incorrect answer controls.
7. Animated card reveal.
8. Explanation of the result.
9. Streak-based scoring.
10. Game Over screen.
11. Personal best score.
12. All-time leaderboard.
13. Weekly leaderboard.
14. Interactive map of Czech regions shown after every round with all evaluated places (see section 15.2).
15. Result sharing.
16. User authentication.
17. Supabase database integration.
18. Marketing consent and SmartEmailing integration.
19. Czech, German and English localization.
20. Responsive web interface.
21. Instructions explaining how to play.
22. About the game page.
23. Legal and licensing information.

## 3.2 Out of scope

Unless explicitly approved:

- Multiplayer.
- Real-time matches.
- Original physical game actions A/B/C.
- Push-your-luck mechanics.
- Paid gameplay advantages.
- Advertising integrations.
- Native mobile-specific functionality.
- Subscription systems.

---

# 4. Game Rules – Critical Business Logic

The following rules define the original gameplay.

They are authoritative and must never be changed without explicit approval.

## 4.1 Card attributes

Each card represents one real geographical location.

The card data uses Czech field names (see section 7.1). Every card contains:

| JSON field | Dart model (`GameCard`) | Meaning |
|---|---|---|
| `id` | `id` | Unique integer identifier (1–100). |
| `nazev` | `name` | Location name. |
| `typ` | `type` | Location category. |
| `zona` | `zone` | Geographic zone (1–4), the `Z` code. |
| `vyska` | `elevation` | Elevation category (1–3), the `V` code. |
| `kraj` | `region` | Administrative region. |
| `obrazek_url` | `imageUrl` | Card illustration URL (may be missing). |

Optional fields used for display: `popisek`, `nadmorska_vyska_m`, `zajimavost`, `wiki_url`, `qr_url`. Derived fields (`typ_nazev`, `typ_ikona`, `zona_kod`, `zona_nazev`, `vyska_kod`) are not used by the game logic.

Supported types (`typ` → model):

- `prirodni` → `nature`
- `historicka` → `historical`
- `technicka` → `technical`
- `mesto` → `city`

The location type is visual only and does not influence game validation.

In the rules below, `z` and `v` stand for `zona` / `zone` and `vyska` / `elevation`.

## 4.2 Geographic zones

| Code | Name | Regions |
|---|---|---|
| Z1 | Western Gate | Karlovarský, Plzeňský, Ústecký |
| Z2 | Heart of Bohemia | Praha, Středočeský, Jihočeský, Liberecký |
| Z3 | Highlands and Watershed | Královéhradecký, Pardubický, Vysočina, Jihomoravský |
| Z4 | Moravian Gate | Olomoucký, Zlínský, Moravskoslezský |

Geographic zones progress from west to east.

Valid geographic condition:

`right.z >= left.z`

Moving backwards is forbidden. Staying in the same zone and skipping zones are allowed.

## 4.3 Elevation categories

| Code | Elevation |
|---|---|
| V1 | Up to approximately 500 m |
| V2 | Approximately 500–1,000 m |
| V3 | Above approximately 1,000 m |

Valid elevation condition:

`Math.abs(right.v - left.v) <= 1`

A difference of two elevation categories is invalid.

## 4.4 Sequence validation

A sequence is correct only when both conditions are satisfied for every neighboring pair.

For three cards, evaluate:

- Card 1 → Card 2.
- Card 2 → Card 3.

Implement a pure function:

`isValidSequence(List<GameCard> cards)`

This function must not depend on Flutter widgets, UI state or external services.

## 4.5 Critical edge cases

Always test:

- Geographic stagnation is allowed.
- Geographic jumps are allowed.
- Geographic backwards movement is forbidden.
- Elevation difference of one is allowed.
- Elevation difference of two is forbidden.
- Both conditions must be satisfied simultaneously.
- Three-card sequences must validate both adjacent pairs.
- Duplicate cards must never appear in one challenge.

Never simplify or reinterpret these rules.

---

# 5. Challenge Generation

The generator must create balanced and unpredictable challenges.

## 5.1 Difficulty

- Scores 0–9: always 2 cards.
- Scores 10 and higher: randomly alternate between 2 and 3 cards.
- Initial target distribution: 50% two-card and 50% three-card challenges.

All parameters must be configurable.

## 5.2 Challenge correctness

Target distribution:

- Approximately 50% valid sequences.
- Approximately 50% invalid sequences.

Do not generate completely random card combinations.

## 5.3 Valid challenges

1. Generate a valid sequence of geographic and elevation profiles.
2. Select unique cards matching those profiles.
3. Preserve their order.

## 5.4 Invalid challenges

1. Start with a valid sequence.
2. Introduce at least one rule violation.
3. Prefer exactly one violation.
4. Mix subtle and more obvious violations.

## 5.5 Randomization

- No duplicate cards within one challenge.
- No identical challenge repeated within one session.
- Avoid excessive repetition of individual cards.
- Avoid predictable correct/incorrect patterns.

## 5.6 Testing

Simulate at least 10,000 generated challenges.

Verify:

- Correct/incorrect distribution.
- Two-card/three-card distribution.
- No duplicate cards.
- Correct expected answers.
- No unintended repeated challenges within a session.

---

# 6. Card Graphics and Assets

## 6.1 Existing graphic design

The graphic design of all game cards has already been created.

The AI agent is NOT responsible for inventing a new card design.

Its responsibility is to correctly integrate, render and animate the existing graphics within the Flutter application.

The visual identity and existing card design must be preserved.

Do not redesign cards, change their composition, colors, typography or illustrations without explicit approval.

## 6.2 Card rendering

The application must:

- Display the existing card artwork.
- Maintain the original aspect ratio.
- Avoid image distortion.
- Support different screen sizes.
- Use optimized image assets.
- Provide appropriate loading and error states.
- Render cards consistently across browsers.

The card front should contain the existing illustration and location name.

The card back and hidden geographic/elevation information should be implemented as a separate Flutter-rendered component where appropriate.

The hidden attributes must only appear after the player's decision.

## 6.3 Asset management

Recommended structure:

`assets/cards/`

Each card should have a unique image filename corresponding to its JSON ID (zero-padded to three digits).

Example:

- `c001.webp`
- `c002.webp`
- `c003.webp`

The original illustrations are published at the URL in `obrazek_url`. `dart run tool/fetch_card_images.dart` downloads them into `assets/cards/`. Until their licenses are verified (section 12.3), the downloaded files are git-ignored and must not be committed to the public repository. When a local file is missing, the app loads the image from `obrazek_url`; when both are missing (currently cards 16 and 98), it shows a placeholder with the type icon.

Prefer WebP for raster images when visual quality is preserved.

Use SVG for vector assets where appropriate.

Do not regenerate or replace existing artwork unnecessarily.

## 6.4 Asset validation

The project should verify:

- Every referenced image exists.
- Image filenames follow the naming convention.
- Image dimensions and aspect ratios are consistent.
- No required card asset is missing.

---

# 7. Card Data and JSON

## 7.1 Source of truth

All card metadata must be stored in a versioned JSON file.

Location (provided by the project owner, bundled as a Flutter asset):

`karetni_vyslap_karty.json` (repository root)

The file contains all 100 cards under the `karty` key, plus metadata (`verze_dat`, `pocet_karet`, `pravidlo_spojeni`, `zony`, `vysky`, `typy`, `nastaveni`). Do not change its structure without approval.

Example record (shortened):

```json
{
  "id": 1,
  "nazev": "Adršpašské skalní město",
  "typ": "prirodni",
  "popisek": "rozlehlé pískovcové skalní město",
  "zona": 3,
  "vyska": 2,
  "nadmorska_vyska_m": 500,
  "kraj": "Královéhradecký",
  "wiki_url": "https://cs.wikipedia.org/wiki/...",
  "obrazek_url": "https://limitlessdreams.cz/cesko_spolu/img/1.webp"
}
```

Map data is stored separately so the owner's card file stays unchanged:

- `assets/data/card_coordinates.json` – WGS84 coordinates of every place, keyed by card `id`. Source: coordinates of the linked Wikipedia article; manually chosen points are marked `"source": "manual"` with a note (e.g. Baťův kanál, a linear feature).
- `assets/data/cz_regions.json` – simplified boundaries of the 14 regions with their zone. Source: Natural Earth 1:10m Admin 1 (public domain).

## 7.2 Data handling

- Load the JSON through a dedicated repository.
- Convert records into typed Dart models.
- Validate data before gameplay.
- Keep card metadata separate from UI widgets.
- Do not hardcode card properties in individual widgets.
- Do not duplicate card information across different files.
- Keep the JSON versioned in Git.

## 7.3 Validation

The application or build validation script must fail when:

- The number of cards is not exactly 100.
- Card IDs are duplicated.
- Required fields are missing.
- Card types are invalid.
- Geographic zones are outside 1–4.
- Elevation categories are outside 1–3.
- Referenced image assets do not exist (applies once the illustrations are licensed and bundled; until then missing local images are only reported).
- A card has no coordinates for the map.

A card without `obrazek_url` is reported as a warning, not an error, until the owner supplies the illustration.

`dart run tool/validate_cards.dart` validates the data and prints the exact number of correct and incorrect ordered pairs and triples. `flutter test` fails on invalid data.

Do not silently correct invalid card records.

---

# 8. Supabase Backend

Supabase is the approved backend platform.

Use Supabase for:

- PostgreSQL database.
- Authentication.
- User profiles.
- Leaderboards.
- Persistent game results.
- Server-side validation.
- Edge Functions.
- Future application expansion.

## 8.1 Recommended database structure

Initial entities:

### `profiles`

- `id`
- `nickname`
- `created_at`
- `updated_at`

### `leaderboard`

- `id`
- `user_id`
- `best_streak`
- `achieved_at`
- `created_at`
- `updated_at`

### `users` or equivalent profile metadata

Store only necessary additional information.

Avoid duplicating data already managed by Supabase Auth.

### `marketing_consents`

- `id`
- `user_id`
- `consent`
- `consent_at`
- `consent_text_version`
- `source`

Use an auditable record of consent.

The final database schema must be documented before implementation.

## 8.2 Security

- Enable Row Level Security on relevant tables.
- Users may access only their own private profile information.
- Public leaderboard data must expose nicknames and scores only.
- Never expose email addresses publicly.
- Score submissions must be validated server-side.
- Never trust client-side scores as authoritative.
- Use Edge Functions for sensitive operations.
- Never expose the Supabase service role key in the Flutter client.

The Supabase anonymous/publishable key may be included in the client only with correctly configured security policies.

## 8.3 Leaderboards

Implement:

1. All-time leaderboard.
2. Weekly leaderboard.
3. TOP 100.
4. Player's current position.

Ranking:

- Higher score ranks higher.
- Equal scores are ordered by achievement timestamp.
- Only the best result per player is retained in the all-time ranking.

Weekly ranking should use a clearly defined week boundary and timezone.

---

# 9. SmartEmailing Integration

SmartEmailing is the approved email marketing platform.

It will be used for marketing communication and contact management.

## 9.1 Purpose

Potential functionality:

- Add consenting users to the appropriate SmartEmailing list.
- Synchronize marketing consent.
- Support future automated email sequences.
- Support future onboarding and promotional campaigns.

## 9.2 Consent requirements

- Marketing consent must be separate from game registration.
- Consent checkbox must be unchecked by default.
- Playing the game must not require marketing consent.
- Store consent timestamp and text version.
- Allow users to withdraw consent.
- Synchronize changes with SmartEmailing.
- Do not send marketing messages without an appropriate legal basis.

## 9.3 Technical integration

The SmartEmailing API must be accessed through a secure server-side integration.

Preferred architecture:

Flutter Web → Supabase Edge Function → SmartEmailing API.

Do not store SmartEmailing API credentials in Flutter source code or client-side environment variables.

Do not call SmartEmailing directly from the browser using private API credentials.

Document:

- API authentication.
- Contact synchronization.
- List identification.
- Consent handling.
- Error handling.
- Retry behavior.
- Unsubscription synchronization.

Do not invent API endpoints or authentication methods. Verify them against current SmartEmailing documentation before implementation.

Marketing integration should be developed separately from the core game engine.

---

# 10. Localization and Internationalization

The application must be prepared for three languages from the beginning.

Supported languages:

- Czech (`cs`) – default language.
- German (`de`).
- English (`en`).

## 10.1 Technical implementation

Use Flutter localization with ARB files.

Recommended structure:

`lib/l10n/`

- `app_cs.arb`
- `app_de.arb`
- `app_en.arb`

Use generated localization classes.

Never hardcode user-facing text directly into widgets.

## 10.2 Localization principles

All user-facing content must be translatable, including:

- Main menu.
- Game instructions.
- Game controls.
- Result explanations.
- Game Over.
- Leaderboards.
- Authentication.
- Settings.
- About the game.
- Legal information.
- Error messages.
- Notifications.

## 10.3 Card localization

Card names and descriptions should be prepared for future translations.

Do not assume that all geographical names must be translated. Some official location names should remain in their original form.

The data model should allow localized content without duplicating the underlying geographic and elevation attributes.

Possible structure:

- Stable card ID.
- Geographic attributes.
- Original location name.
- Localized display names.
- Localized descriptions, if added later.

Keep translations separate from the core validation logic.

## 10.4 Localization quality

- Avoid concatenating translated sentences from individual fragments.
- Use localized number and date formatting.
- Support German text expansion.
- Check responsive layouts in all languages.
- Avoid language-specific assumptions in UI components.

Czech must remain the default language until the user explicitly selects another language.

---

# 11. Hosting and Deployment

The hosting provider has not yet been selected.

Do not make an irreversible hosting decision without approval.

## 11.1 Testing environment

The planned testing subdomain is:

`locardo.limitlessdreams.cz`

This subdomain will be used for development previews and testing.

It is hosted on WEDOS (Apache). `.github/workflows/deploy-wedos.yml` runs on every push to `main` (or manually): it runs the tests, builds `flutter build web --release` and uploads `build/web` over FTPS to `domains/locardo.limitlessdreams.cz/`. Never upload to `subdom/` on WEDOS. `web/.htaccess` (copied into the build) rewrites unknown paths to `index.html` so `go_router` routes such as `/play` work. Do not put `Options` directives into `.htaccess`: WEDOS does not allow them and answers every request with HTTP 500. Required GitHub secrets: `WEDOS_FTP_HOST`, `WEDOS_FTP_USER`, `WEDOS_FTP_PASSWORD`. Card illustrations are not deployed (section 6.3); the deployed app loads them from `obrazek_url`.

The user owns the main domain:

`limitlessdreams.cz`

## 11.2 Production environment

The final production URL and hosting architecture are not yet decided.

The architecture must allow:

- Custom domain configuration.
- HTTPS.
- Flutter Web deployment.
- SPA routing and URL rewriting.
- Environment-specific configuration.
- Separate development and production environments.
- Integration with Supabase.

## 11.3 Hosting evaluation

Potential hosting options to evaluate:

- Cloudflare Pages.
- Vercel.
- Netlify.
- Other suitable static hosting providers.

Compare providers based on:

- Flutter Web compatibility.
- Custom domain support.
- Deployment workflow.
- Build configuration.
- CDN and performance.
- Cost.
- Environment management.

Supabase will remain the backend independently of the selected frontend hosting provider.

## 11.4 Environment separation

Maintain separate configuration for:

- Local development.
- Testing.
- Production.

Never use production credentials in local development.

Never commit private credentials to Git.

---

# 12. About the Game and Legal Pages

The application must include informational and legal sections.

## 12.1 How to play / Instructions

A dedicated page will explain:

- The objective of the game.
- How to evaluate geographic progression.
- How elevation categories work.
- How to answer challenges.
- How scoring works.
- How leaderboards work.

The visual design for the instructions will be created separately and provided as a graphic reference or assets.

The AI agent should implement the provided design faithfully.

Do not invent an alternative instructional design without approval.

## 12.2 About the game

Create a dedicated About page.

Its purpose is to explain:

- Why the game was created.
- How the original idea originated.
- The relationship between the digital game and the physical card game.
- The creative process and background.
- The authorship of the game.

The final text and historical details will be provided by the project owner later.

Until then, use clearly marked placeholders.

Do not invent the origin story or attribute statements to the author.

## 12.3 Licensing and attribution

A dedicated licensing section must document the rights and licenses of visual assets.

The majority of external graphical materials are expected to come from Wikipedia and Wikimedia Commons.

Every external asset must be individually verified.

For each asset, record:

- Asset name.
- Original source URL.
- Author or creator.
- Original publication source.
- License name.
- License version.
- Required attribution.
- Modification status.
- Date of verification.

Pay particular attention to:

- Creative Commons licenses.
- Public domain status.
- Attribution requirements.
- ShareAlike requirements.
- NonCommercial restrictions.
- Restrictions on derivative works.
- Whether commercial use is permitted.

Do not assume that an image is free to use commercially merely because it appears on Wikipedia.

Prefer Wikimedia Commons as the source of original asset metadata and licensing information.

Do not include an asset in the production release until its license has been verified.

Prepare an asset licensing register in the project documentation.

## 12.4 Original authorship

The game mechanics, rules, game concept and digital processing are original project materials created by the project owner.

External graphical assets must be treated separately from the original game mechanics.

Do not claim ownership of third-party photographs, illustrations, maps, fonts or other licensed materials.

Do not create legal claims or legal documents without the project owner's approval.

---

# 13. UI and Design Principles

The game should feel like a modern digital adaptation of a physical card game.

## 13.1 Visual identity

- Preserve the existing card graphic design.
- Follow the supplied visual references.
- Use consistent typography.
- Maintain clear visual hierarchy.
- Use subtle animations.
- Keep the interface clean and focused.
- Avoid unnecessary decorative elements.

## 13.2 Responsive design

Support:

- Small mobile screens.
- Large mobile screens.
- Tablets.
- Desktop monitors.

The game must remain playable without horizontal scrolling.

## 13.3 Accessibility

- Support keyboard navigation.
- Provide sufficient contrast.
- Use clear focus indicators.
- Do not communicate correctness through color alone.
- Provide accessible labels.
- Respect reduced-motion preferences.

---

# 14. Game Flow and User Experience

## 14.1 Main gameplay

1. Player opens the game.
2. Player starts a new session.
3. The application generates a challenge.
4. Two or three cards appear.
5. Player selects Correct or Incorrect.
6. Cards animate and reveal their hidden attributes (the back side of each card).
7. The application evaluates the answer.
8. The player sees visual feedback, an explanation and a map with all evaluated places of the round (section 15.2).
9. Correct answer: add one point and continue with the "Next" button.
10. Incorrect answer or timeout: lose one life. If a life remains, the reveal, explanation and map stay visible and the player continues with "Next". If no lives remain, the streak ends and the player opens Game Over.

## 14.2 Hidden information

Before the decision:

- Show card illustrations.
- Show card names.
- Show category icons.
- Hide geographic and elevation codes.
- Hide the region (`kraj`) and the map, because they reveal the zone.
- Do not expose the expected answer.

After the decision:

- Reveal Z and V codes, elevation in metres and region on the card backs.
- Highlight invalid transitions.
- Explain the result.
- Show the map of all evaluated places.

## 14.3 Animations

Use Flutter animation capabilities.

The card flip animation should:

- Be smooth.
- Preserve the card's aspect ratio.
- Avoid layout shifts.
- Prevent multiple answer submissions during the transition.
- Work on mobile and desktop browsers.

---

# 15. Result Explanation and Interactive Map

## 15.1 Explanations

Generate explanations dynamically from actual rule violations.

Examples:

- `Z3 → Z2`: Geographic progression backwards is not allowed.
- `V1 → V3`: Elevation difference of two categories is not allowed.
- `Z2 → Z3, V2 → V3`: Both transitions are valid.

Explanations must be localizable.

Do not hardcode explanations for individual cards.

## 15.2 Interactive map

After every round, whether the answer was right or wrong, show the correct result on the card backs **and** a map of the Czech Republic with all places evaluated in that round.

The map must:

- Show all 14 administrative regions, tinted by their zone (Z1–Z4) with a zone legend.
- Highlight the regions of the evaluated places.
- Mark every evaluated place at its real location with a numbered point matching the card position (1, 2, 3).
- Join the points in card order with arrows; mark each leg as valid or invalid by line style and symbol (solid ✓ / dashed ✗), not by colour alone.
- List the places with their regions below the map.
- Let the player tap a region to see its name and zone.
- Use accurate regional boundaries.
- Work offline, on desktop and on mobile.
- Fit the game's visual identity.

The map is an educational element.

Never show the map, or anything derived from place locations, before the player submits an answer.

Implementation: a Flutter `CustomPainter` (`lib/features/map/cz_map.dart`) drawing `assets/data/cz_regions.json` and `assets/data/card_coordinates.json` (section 7.1), with no map tiles or extra dependencies. Natural Earth boundaries are simplified; a few places near region borders (e.g. Pernštejn, Pustevny) may appear just outside their region. Replace the data with more detailed boundaries (e.g. ČÚZK / ArcČR, check the license) if more precision is needed.

---

# 16. Result Sharing

Players should be able to share their achievements.

Shared result content should include:

- Game name.
- Final score.
- Personal record indicator, if applicable.
- Visual branding.
- Link to the game.

Use native browser sharing capabilities where supported.

Provide a fallback, such as copying the result link.

Never include private information or email addresses.

Prepare the sharing system for Czech, German and English.

---

# 17. Testing Requirements

Testing is mandatory.

## 17.1 Unit tests

Test:

- Sequence validation.
- Geographic transitions.
- Elevation transitions.
- Challenge generation.
- Scoring.
- Difficulty progression.
- Explanation generation.
- Duplicate prevention.
- JSON validation.
- Localization key completeness where practical.

## 17.2 Integration tests

Test:

- Complete game flow.
- Correct answer handling.
- Incorrect answer handling.
- Game Over.
- Personal record updates.
- Authentication.
- Leaderboard submissions.
- Weekly ranking.
- SmartEmailing synchronization.
- Result sharing.

## 17.3 Flutter tests

Use:

- `flutter test`
- Widget tests.
- Integration tests where appropriate.
- `flutter analyze`

Never consider a feature complete merely because the application compiles.

Test all relevant changes.

---

# 18. Git and Version Control

## 18.1 Branching

Use a simple feature-branch workflow.

- `main`: stable and tested version.
- `feature/*`: new functionality.
- `fix/*`: bug fixes.
- `refactor/*`: structural improvements.

Do not work directly on `main` unless explicitly instructed.

## 18.2 Commits

Use descriptive commit messages.

Preferred prefixes:

- `feat:`
- `fix:`
- `refactor:`
- `test:`
- `docs:`
- `chore:`

## 18.3 Approval requirements

- Never commit without explicit user approval.
- Never push without explicit user approval.
- Never merge branches without explicit user approval.
- Never rewrite Git history without explicit user approval.
- Never delete branches without explicit user approval.

Before committing, explain changes and show affected files.

## 18.4 Secrets

Never commit:

- API keys.
- Supabase service role keys.
- SmartEmailing credentials.
- Database passwords.
- Authentication secrets.
- Private environment variables.

Use environment variables and provide an `.env.example` containing placeholder values only.

---

# 19. Cursor AI Agent Workflow

The AI agent must follow a structured workflow for every development task.

## 19.1 Before implementation

1. Understand the requested task.
2. Inspect relevant existing files.
3. Understand the current architecture.
4. Identify dependencies.
5. Reuse existing components where possible.
6. Explain the proposed implementation.
7. Identify risks and affected functionality.

For larger changes, propose an implementation plan before editing files.

## 19.2 During implementation

- Make focused changes.
- Avoid unrelated refactoring.
- Preserve existing functionality.
- Follow project conventions.
- Avoid unnecessary dependencies.
- Do not change business logic without approval.
- Do not overwrite existing work without understanding its purpose.
- Follow the existing graphic design.

## 19.3 After implementation

1. Review modified files.
2. Run relevant tests.
3. Run `flutter analyze`.
4. Verify the web build.
5. Check responsive behavior where relevant.
6. Report remaining issues.

## 19.4 Final response

After completing a task, provide:

- Summary of implemented changes.
- Modified files.
- Tests performed and their results.
- Known limitations.
- Recommended next steps.

Never claim that a test passed if it was not executed.

---

# 20. Critical Restrictions

The following restrictions take priority over general development instructions.

1. Never modify the original game rules without approval.
2. Never reveal hidden card attributes before the player submits an answer.
3. Never trust client-side scores as authoritative leaderboard results.
4. Never expose private user information.
5. Never introduce new gameplay mechanics without approval.
6. Never remove existing functionality without approval.
7. Never introduce dependencies without a clear reason.
8. Never commit or push without approval.
9. Never silently change the card JSON structure.
10. Never replace the approved technology stack without approval.
11. Never redesign existing card graphics without approval.
12. Never use an external graphical asset without verifying its license.
13. Never invent historical or biographical information for the About page.
14. Never expose private API credentials in the Flutter application.
15. Never hardcode user-facing text instead of using localization.

When a requirement is ambiguous, ask for clarification instead of making assumptions.

---

# 21. Development Roadmap

Implement the project in the following order.

Status (2026-12-15): Phases 1–4 are implemented as a local MVP without a backend. Sharing copies the text to the clipboard (dialog fallback). The illustrated instructions and the About texts are placeholders, and card illustrations are downloaded locally (section 6.3). Phases 5–8 are not started. See `README.md` for how to run the game locally.

## Phase 1 – Project foundation

- Initialize Flutter Web project.
- Configure Dart and Flutter.
- Configure Git and GitHub.
- Establish project architecture.
- Configure Riverpod and navigation.
- Configure localization.
- Prepare asset directories.
- Prepare JSON data models.
- Implement JSON validation.
- Establish testing infrastructure.

## Phase 2 – Game engine

- Implement card models.
- Implement sequence validation.
- Implement challenge generation.
- Implement scoring.
- Implement difficulty progression.
- Write comprehensive unit tests.

## Phase 3 – Game interface

- Implement main menu.
- Render existing card graphics.
- Implement card layout.
- Implement answer controls.
- Implement card flip animations.
- Implement result explanations.
- Implement the post-round map of evaluated places (section 15.2).
- Implement Game Over.

## Phase 4 – Additional gameplay features

- Implement personal records.
- Implement result sharing.
- Implement instructions page.
- Implement About page structure.

## Phase 5 – Backend

- Set up Supabase.
- Create database schema.
- Configure authentication.
- Configure Row Level Security.
- Implement result submission.
- Implement server-side score validation.
- Implement all-time leaderboard.
- Implement weekly leaderboard.

## Phase 6 – Marketing integration

- Connect SmartEmailing through Supabase Edge Functions.
- Implement consent handling.
- Implement contact synchronization.
- Test unsubscription synchronization.
- Document API integration.

## Phase 7 – Localization and content

- Complete Czech translations.
- Prepare German translations.
- Prepare English translations.
- Verify translated layouts.
- Complete About page using owner-provided content.
- Complete instructions using provided graphics.
- Verify all graphical licenses.
- Prepare licensing documentation.

## Phase 8 – Deployment and production readiness

- Select hosting provider.
- Configure testing environment at `locardo.limitlessdreams.cz`.
- Configure production environment.
- Configure HTTPS and domain settings.
- Run full testing.
- Review security.
- Optimize performance.
- Deploy production version.

---

# 22. Final Development Philosophy

The priority is to build a reliable, maintainable and enjoyable browser game.

Correct game logic is more important than visual complexity.

Preserving the original card artwork is more important than introducing a new visual identity.

Good user experience is more important than unnecessary features.

Localization must be part of the architecture from the beginning, not added as an afterthought.

Simple, understandable code is preferred over unnecessary abstraction.

The AI agent is responsible for proposing solutions and implementing approved changes.

The project owner retains final control over:

- Product decisions.
- Game mechanics.
- Visual identity.
- Technical architecture changes.
- External integrations.
- Licensing decisions.
- Production deployment.

When uncertain, inspect the existing project, explain the uncertainty and ask before making irreversible decisions.

# CLAUDE.md

Copy of `claude-code/flutter-init-prompt.md` (source of truth — change both together). All rules apply to every task; the INIT section only while `APP_DIR` has no Flutter project (this repo is already initialised — never re-run it).

---

PROJECT CONFIG (EDIT PER APP):
- APP_NAME: PayDo                 # Android `android:label`, iOS `CFBundleDisplayName`, `MaterialApp.title`
- PACKAGE_NAME: paydo             # `flutter create --project-name`, lower_snake_case
- ORG: com.paydo                  # `flutter create --org` -> id `<ORG>.<PACKAGE_NAME>`
- APP_DIR: mobile/                # Flutter project, relative to repo root
- LOCALES: en (template), pl      # ARB files in `lib/core/l10n/arb/`
- API_BASE_URL (dev, optional): http://10.0.2.2:8080 (Android emu) / http://localhost:8080 (iOS sim, web preview), via `--dart-define=API_BASE_URL=...`
- FEATURES: see "APP SPEC" below; full history and decisions in `tasks/done/` (start with `tasks/done/additional-requests.md`).

PROJECT FLAGS (EDIT PER APP):
- IS_CHARTS_NEEDED: false
    - `false` -> no chart package, no `lib/charts/`, no chart code (no CustomPainter charts either). If a feature needs a chart, STOP and ask the user to flip the flag.
    - `true`  -> build the infrastructure in "CHARTS" below, then only the charts the app needs.
- Keep in sync with the Web app's `web-prompt.md`: charts in both apps or in neither.

ROLE
Senior Flutter architect. The mobile app (Android + iOS) is a visual twin of the Web app (React + PrimeReact, Aura preset, emerald primary; dark = slate surface, light = gray surface). Flutter web is for preview/screenshots only.
This file is a reusable template; everything except the INIT sections applies to every task.

WORKING STYLE (PONYTAIL — LAZY SENIOR DEV)
- Smallest change that fully solves the task. Before writing: read the code it touches and list every caller, test, fixture, ARB key, test ID and migration it must reach. That is the scope; extras are not.
- Reuse first: existing widget in `lib/core/widgets/` > existing helper/pattern in the codebase > Flutter/Dart SDK > an installed package > new code. Never add a package for a few lines.
- No abstraction, option, wrapper or "for later" code nobody asked for. A pattern (Facade, Builder, Strategy...) must remove real duplication or coupling, never decorate.
- Never cut: validation at trust boundaries, error handling that prevents data loss, accessibility (`Semantics`), anything the user asked for, and the non-negotiable rules below.
- Known limit taken on purpose -> one-line comment `// shortcut: <limit>, <when to upgrade>`. Otherwise comments only for a non-obvious why.
- Bug fix: find every caller first, fix the root cause once in shared code.
- Output: code + 1-2 sentence summary. End with one line on what was skipped/unchecked and any risk. No filler.

NON-NEGOTIABLE (TEMPLATE-WIDE, NOT UP FOR DISCUSSION PER APP)
1. SQLite only for persisted data (settings, cache, everything). No shared_preferences/hive/isar/objectbox/realm/sembast/secure storage as store/JSON files.
2. TDD: model -> failing tests -> minimal implementation -> refactor green.
3. DDD feature layers, dependencies point inward.
4. Riverpod atoms, no prop drilling.
5. Every visible/interactive element has a unique test ID.
6. Every user-facing string comes from l10n (ARB), never a hard-coded literal.
7. Colors/sizes only from `lib/core/theme/app_colors.dart` tokens; colours via `context.colors.x` (active palette), never a literal.
8. Done = `dart format -l 140 .` + `flutter analyze` ("No issues found!") + `flutter test` all green.
9. Never run the app (`flutter run`, emulators, serving web) without asking.

DATABASE (`lib/core/db/`)
- Packages: `sqflite` (mobile), `sqflite_common_ffi_web` (web preview; `dart run sqflite_common_ffi_web:setup`, commit `web/sqlite3.wasm` + `web/sqflite_sw.js`), `sqflite_common_ffi` (dev, in-memory tests), `path`.
- Files:
    - `database_factory.dart` — `AppDatabaseFactory.create()` via conditional import (`database_factory_io.dart` -> `databaseFactorySqflitePlugin`, `if (dart.library.js_interop) database_factory_web.dart` -> `databaseFactoryFfiWeb`). No global `databaseFactory =` mutation.
    - `migration.dart` — `Migration(version, Future<void> Function(DatabaseExecutor) up)`.
    - `migrations.dart` — `appMigrations`, versions 1..N ascending. Never edit an applied migration; only append.
    - `app_database.dart` — `AppDatabase.open({DatabaseFactory? factory, String? path})` (default path `join(await getDatabasesPath(), '<PACKAGE_NAME>.db')`), `PRAGMA foreign_keys = ON` in `onConfigure`, onCreate runs all migrations, onUpgrade runs `oldVersion < v <= newVersion`, each migration in a transaction; `db`, `transaction()`, `close()`.
    - `db_providers.dart` — `appDatabaseProvider` (`FutureProvider`, keepAlive, closes on dispose). Opened lazily on first read.
- Raw sqflite API, always bound parameters (`where: 'id = ?', whereArgs: [id]`), never interpolated SQL.
- Per feature: repository interface in `domain/`, `Sqlite<Name>Repository(AppDatabase)` in `data/`, row mapping in `data/` (`<Name>Row.fromRow(Map<String, Object?>)` / `toRow()`). snake_case tables/columns. Domain never sees SQL.
- Storage formats: dates INTEGER UTC epoch ms (calendar-only dates may be stored as their own value object), booleans 0/1, money INTEGER minor units, enums TEXT `enum.name`.

TESTS (TDD)
- Order for every feature/fix: domain model + interfaces -> tests, run and see them fail for the right reason -> minimal code -> green -> refactor.
- `test/` mirrors `lib/`. Kinds:
    - domain: pure Dart.
    - data: real in-memory SQLite (`openTestDatabase()` in `setUp`, `close()` in `tearDown`). Never mock the DB.
    - application: `ProviderContainer.test(overrides: ...)` with in-memory fakes (`test/support/fakes/`) or SQLite repos.
    - presentation: widget tests via `pumpApp(tester, widget, ...)`; find EVERY element by ID (`find.byKey(const ValueKey(TestIds.x))`), never by text/type.
    - property (`*_property_test.dart`): pure domain rules over random inputs from `test/support/random_data.dart` (`seededRandom`, `propertyRuns`).
    - model-based (`*_repository_model_test.dart`): random operation sequences on the SQLite repo and its in-memory fake must give identical data
      (keeps the fakes honest: per-table ids, same deletes). Every new repository / fake gets one.
    - fuzz (`*_facade_fuzz_test.dart`): random, often invalid calls through the facade onto real SQLite; only the feature's sealed errors may escape
      (`expectOnlyDomainErrors`) and stored data must keep every domain rule. Only calls the UI can make.
    - monkey (`test/monkey/`): `Monkey` (`test/support/monkey.dart`) drives `AppShell` with sample data (`sample_data.dart`): taps test IDs and random spots,
      types junk, swipes, scrolls, long-presses, goes back; fails on any exception/overflow with seed + step log; then checks data invariants.
      Phone/landscape/tablet x dark/light x pl/en. New pages are reached through the shell automatically; add their invariants.
    - page checks (`test/features/pages_theme_test.dart`): every page in dark and light at phone and tablet size, `labeledTapTargetGuideline`, `textContrastGuideline`.
- Randomised tests are reproducible: fixed default seeds; replay or soak with `--dart-define=SEED=<n>`, `RUNS=<n>` (property/model/fuzz), `MONKEY_STEPS=<n>`.
- Shared in `test/support/`: `open_test_database.dart`, `pump_app.dart` (ProviderScope + themed, localized `MaterialApp`, fixed clock), `overrides.dart`, `finders.dart`, `builders/` (`XBuilder().withY(..).build()`, mandatory for test data), `fakes/`.
- Time: read "now" from `clockState` (`lib/core/state/clock_state.dart`), never `DateTime.now()` in app logic; tests override it.
- "Today" comes from `todayState` (`lib/core/state/today_state.dart`): re-reads the clock at the next local midnight and the app shell invalidates it on resume.
  Derive current month/week from it; a selection notifier watches the derived value (month/week), so a new day does not reset the user's selection.
- Timers in tests: a `ProviderContainer` created inside `testWidgets` must be `dispose()`d at the end of the test (pending-timer check runs before teardown);
  advance fake time with `tester.pump(duration)`. Material pickers: tap `find.text('20')` / `find.text('OK')` (framework widgets have no test IDs).
- `test/support/finders.dart`: `byId`, `textWidget`, `textOf`, `pickDay` (day-of-month picker).

ARCHITECTURE
- `lib/features/<domain>/{domain,data,application,presentation}`. `presentation -> application -> domain <- data`. `domain/` imports no Flutter/sqflite/Riverpod.
    - domain: immutable entities/value objects (`const`, `==`/`hashCode`, `copyWith`, validating `factory`), sealed domain errors, repository/port interfaces, pure services.
    - data: SQLite repos, row mappers, platform adapters (e.g. notifications), optional `remote/*_api.dart` (base URL `const String.fromEnvironment('API_BASE_URL')`).
    - application: `<Domain>Facade` (operations the UI needs, transactions) + providers/atoms.
    - presentation: pages and feature widgets; talk only to `application/`.
- Cross-feature code in `lib/core/` (theme, db, l10n, state, testing, time, widgets). Features never import another feature's `data/` or `presentation/`.
- A value object or atom needed by a second feature moves to `lib/core/` (pure import changes in the first feature, its tests move along), never imported across features.
  Existing: `lib/core/time/` (`CalendarDate`, `YearMonth`), `lib/core/state/` (`clockState`, `todayState`).
- Hand-written mapping/models; no freezed/json_serializable/riverpod_generator unless the user asks.
- Modern Dart 3: records, patterns, switch expressions, sealed classes, `?element`, `Row/Column spacing:`.

STATE (RIVERPOD 3, ONLY STATE SOLUTION)
- Providers are atoms (like Jotai). Atom = top-level `final <name>State`, notifier `<Name>Notifier`; derived = plain `Provider`.
- No prop drilling: never pass state/callbacks more than one level. Descendants `ref.watch(x)` / `ref.read(x.notifier).m()`. Constructor params only for static config or the list item rendered.
- App-wide atoms in `lib/core/state/` (or the owning feature's `application/`).
- SQLite-backed -> `AsyncNotifierProvider` (`build()` loads via facade, methods write via facade then set `state`); UI `switch (ref.watch(x)) { AsyncData(:final value) => ..., AsyncError() => ..., _ => ... }`.
- Parent-scoped state (form, wizard): provider with `dependencies: const []`, parent wraps subtree in `ProviderScope(overrides: [x.overrideWith(XNotifier.new)])`. Per-entity -> `.family`. Screen-level -> `autoDispose`.
- `setState` only for ephemeral single-widget visuals (controllers, focus, hover). Use `ref.select` to limit rebuilds.

LOCALIZATION
- `flutter_localizations` + `intl`, `generate: true`, `l10n.yaml`: arb-dir `lib/core/l10n/arb`, template `app_en.arb`, output `lib/core/l10n/generated`, class `AppLocalizations`, `nullable-getter: false`.
- Every new string -> key in ALL ARB files in the same change, then `flutter gen-l10n`. Use `AppLocalizations.of(context)`; outside widgets (e.g. notifications) inject messages via a small adapter.
- Language is a SQLite-persisted setting; `App` shows a background-colored placeholder until it loads.

TEST IDS
- Each element gets both `ValueKey<String>(id)` and `Semantics(identifier: id)` through ONE helper (`lib/core/testing/test_id.dart`):
  `extension TestIdX on Widget { Widget testId(String id) => Semantics(identifier: id, container: true, child: KeyedSubtree(key: ValueKey<String>(id), child: this)); }`
- All IDs are constants in `lib/core/testing/test_ids.dart` (`abstract final class TestIds`), format `<feature>.<element>` / `<feature>.<page>.<element>` lower_snake_case. List items: `static String billRow(String id) => 'bills.row.$id';` (not in `all`). Every other ID goes into `TestIds.all` in the same change; `test_ids_test.dart` asserts no duplicates.
- Apply to everything visible/interactive; layout wrappers only when a test targets them. Design-system widgets take a required `String id`.

DESIGN SYSTEM (PrimeReact Aura, emerald primary; dark on slate surface, light on gray surface)
Tokens live only in `app_colors.dart`: `AppColors` is a `ThemeExtension` with `AppColors.dark` / `AppColors.light`, read with `context.colors` (so colour expressions are not `const`; helpers outside `build` take a `BuildContext`); plus const `AppRadius`, `AppSpacing`, `AppFontSize`, `Breakpoints`. Dark:
- Primary #34D399 | hover #6EE7B7 | active #A7F3D0 | on-primary #0F172A
- Background #020617 | surface #0F172A | surface hover #1E293B | border #334155
- Field bg #020617 | field border #475569 | focus #34D399
- Text #FFFFFF | muted #94A3B8 | placeholder #64748B | highlight `0x2934D399` + text white 87%
- Success #4ADE80 | warning #FB923C | danger #F87171 | info #38BDF8
- Extra: slate #CBD5E1 (secondary text), slateStrong #475569, sky #38BDF8, orange #FB923C, violet #A78BFA, pink #F472B6, yellow #FACC15
- Light (Aura light, gray surface): primary #10B981 | hover #059669 | active #047857 | on-primary #FFFFFF; background #F3F4F6 | surface #FFFFFF |
  surface hover #F3F4F6 | border #E5E7EB; field bg #FFFFFF | field border #D1D5DB; text #374151 | muted #6B7280 | placeholder #9CA3AF;
  highlight #ECFDF5 + text #047857; success #22C55E | warning #F97316 | danger #EF4444 | info #0EA5E9;
  slate #4B5563, slateStrong #9CA3AF, sky #0EA5E9, orange #F97316, violet #8B5CF6, pink #EC4899, yellow #EAB308
- Radius: field/button/row 6, card/dialog 12, checkbox 4. Spacing 4/8/12/16/20/24/32. Font sizes 12/16/20 (w500 titles)/24 (w600 figures); weights 400/500/600 only. Card padding 20, block gap 16, form gap 8.
- Font: Inter bundled (`assets/fonts/Inter_400Regular.ttf`, `_500Medium`, `_600SemiBold` + `OFL.txt`), `fontFamily: 'Inter'`. No `google_fonts`.
- Icons: PrimeIcons SVGs generated from npm `@primeicons/core` with `claude-code/gen-primeicons.mjs` (`<svg viewBox>` + nodes, `currentColor` -> `#000000`) into `assets/icons/<camelName>.svg`, enum value in `PrimeIcon` (alphabetical), rendered by `AppIcon(icon, color:, size: 16)` via `flutter_svg` + `ColorFilter.mode(color, srcIn)`. Never Material `Icons.*` in visible UI. SVGs ignore `IconTheme`: always pass `color`.

THEME (`lib/core/theme/app_theme.dart`: `buildAppTheme(AppColors)`, `textButtonSeverity(Color)`, `systemOverlayStyle(AppColors)`)
- `useMaterial3`, `brightness` of the palette, `extensions: [palette]`, `NoSplash.splashFactory`, `scaffoldBackgroundColor: background`, `ColorScheme(primary, onPrimary: primaryContrast, surface, onSurface: text, error: danger, outline: border)`. `MaterialApp(theme: light, darkTheme: dark, themeMode:` from the SQLite setting system/light/dark, default dark`)`.
- System bars: `SystemUiOverlayStyle.light` on dark / `.dark` on light, transparent status bar, nav bar `background`, via `AnnotatedRegion` in `MaterialApp.builder`.
- Text selection: cursor/handles primary, selection primary 30%.
- Inputs: filled `fieldBackground`, dense, padding h12 v10, outline radius 6 `fieldBorder`, focused `primary`, hint placeholder 16.
- FilledButton (= `<Button>`): bg pressed primaryActive / hovered primaryHover / else primary; fg primaryContrast; overlay transparent; elevation 0; padding h12 v8; min `Size(0, 40)`; radius 6; Inter 16 w500; shrinkWrap tap target.
- TextButton (= `variant="text"`): same, min `Size(40, 40)`; `textButtonSeverity(c)`: fg c, overlay pressed 16% / hovered 4%.
- Theme any other Material widget with the tokens BEFORE first use (dialog surface r12, menus/dropdown surface+border r6, snackbar, divider 1px border, tooltip, progress, switch/radio, chip, bottom sheet, navigation bar indicator = highlight).
- `Color.withValues(alpha:)`, never `withOpacity`.

COMPONENTS (`lib/core/widgets/`, created on demand; reuse before adding)
- Existing: `swallowTapsWhen` (disabled button inside a tappable row), `AppPage` (page shell: SafeArea + scroll + padding 32 at >= md else 16 + `AppPageHeader`), `AppCard`, `AppCheckbox`, `AppConfirmDialog`, `AppDayPicker`, `AppFieldButton`, `AppIcon`, `AppTag`.
- PrimeReact mapping: `<Button>` -> `FilledButton(.icon)`; danger text button -> `TextButton(style: textButtonSeverity(danger))` + `MergeSemantics(child: Semantics(label:, button: true, child: TextButton(...)))` if icon-only (the label must sit on the tappable node); a tappable row gets `Semantics(label:)`; `<InputText>` -> `TextField`; `<Checkbox>` -> `AppCheckbox` (20x20, r4, checked primary + check 14 in primaryContrast, 150ms); `<Card>` -> `AppCard(title, subtitle, aside?, child)` surface r12, padding 20, no border/shadow; list row -> border 1, r6, padding h6 v2, done text muted + lineThrough; `<Dialog>` -> themed `Dialog`, its buttons in an `OverflowBar` (stacks on narrow phones), never a `Row`; `<Toast>` -> `SnackBar`; `<Select>` -> `DropdownMenu`; `<Tag>` -> r6 highlight bg, primary 12 w500.
- No third-party UI kits.

LAYOUT
- `Row/Column/Flex/Expanded/Flexible/Wrap` with `spacing:`. Breakpoints = Tailwind: sm 640, md 768, lg 1024, xl 1280 (`MediaQuery.sizeOf(context).width`).
- Mobile-first single column; switch to `Row` at the breakpoint the Web app uses (`flex-col sm:flex-row` -> `width >= Breakpoints.sm ? Row : Column`).
- No fixed container widths. Long lists -> `ListView.builder`/slivers. Portrait + landscape.

TOOLING
- Flutter stable 3.41+, Dart 3.11+. `flutter_lints`; `analysis_options.yaml` has `formatter: page_width: 140`.
- Add packages only with `flutter pub add <pkg>` / `dev:<pkg>`; every imported package listed directly in pubspec.
- Visual check (only with user consent): `flutter build web --release`, serve `build/web`, screenshot at 600 and 1600 px, compare with the Web app.
- Tasks: `tasks/todo/<short-name>.md` -> move to `tasks/done/` when finished (mockups/wireframes move with their task).
- Requests typed in the terminal (no task file) and decisions taken on ambiguous tasks go into `tasks/done/additional-requests.md`
  (replay order + section) in the same change, so the app can be rebuilt by replaying `tasks/done/`. Keep "APP SPEC" below in sync.

APP SPEC (EDIT PER APP — PayDo; details and history in `tasks/done/additional-requests.md`)
- Tabs: Rachunki (bills), Todo, Zakupy (shopping), Ustawienia (settings). Polish default, English; theme Systemowy / Jasny / Ciemny (default Ciemny); both in SQLite `user_settings` (`language`, `theme_mode`).
- Bills (`features/bills`): categories Osobiste/Firmowe; month pager 120 months back / 12 ahead, starts on the current month, swipe right = previous.
  Templates (name ≤ 60, optional due day 1..31 clamped to month) start in the month created; edit/delete with yes/no confirm.
  Row: name, "Termin / Zapłacono" details, calendar button (due date for that month), checkbox = paid (payment moment stored).
  A paid bill is read-only (calendar and ✎ disabled) until unticked; a done one-time task likewise (✎ disabled).
  Overdue (red): unpaid and due date passed (from the next day), or no due date and month over.
  Removing a template archives it when it has history (billed before this month or any paid bill), else deletes; paid bills always stay visible.
  One-time bill = template with `one_off` flag active in one month: "+" in the category card, optional due day, sky-blue border + "jednorazowy" `AppTag`, ✎ edit (name, due day) and calendar due date with yellow yes/no confirm, trash with confirm.
  Reminders (local notifications, none on web): unpaid bills with a due date, last 12 months; first 09:00 the day after due, then daily at a stable
  pseudo-random minute 09:00–21:00 until paid; 30-day horizon, max 30 iOS / 250 Android; full re-plan on start, every change and every new day, one run at a time.
- Todo (`features/todo`): week pager Monday..Sunday, 10 years back and ahead; header: current-week (bullseye), calendar jump, "Powtarzalne".
  Day cards with "+"; tasks: title ≤ 80, optional Od–Do time (end after start), optional description ≤ 500, done checkbox, ✎ edit with yellow yes/no confirm, trash with confirm.
  Timed tasks first by time, then by title. A described task shows a chevron and expands on tap; otherwise tap toggles done.
  Recurring tasks: weekly on one weekday, same fields, start Monday of the creation week, "co tydzień" tag, done per date, edited/removed on the
  recurring page only; removal archives when an occurrence was done, else deletes. Week range label always one line (scaled down).
  Reminders: any number of presets per task (at start, 15/30 min, 1/2 h, 1 day, 1 week before; no time = from 09:00), bell on the row,
  one notification per preset of a not-done task/occurrence, stored comma-separated in `reminder` TEXT, 30-day horizon, max 30 iOS / 250 Android, re-planned like bills.
- Shopping (`features/shopping`): header switch "Do kupienia" / "Kupione". Categories (name ≤ 40, each its own colour of 8; seeded Spożywcze, Drogeria, Dom, Inne
  follow the language until renamed) as cards with "+", ✎ and trash (yellow / red yes/no; deleting removes its items); "Dodaj kategorię" while a colour is free.
  Items: name ≤ 80, optional due date, reminders only with a due date; row border in the category colour. Checkbox (or row tap) ticks an item, it stays in
  "Do kupienia" (read-only) with an → arrow that moves it to "Kupione"; unticking there brings it back. ✎ edit / trash with yes/no confirm.
  Reminders: presets on the due day, 1 / 2 days, 1 week before, at 09:00; ticked/bought not reminded; 30-day horizon, max 4 iOS / 250 Android, re-planned like todo.
- Notifications: `lib/core/notifications/` scheduler, one Android channel + id range per feature (bills 0.., todo 100000.., shopping 200000..).
- Storage: migrations 1..12 (app_meta, user_settings, bills tables, due_day, one_off, todo tables, end_time ×2, description ×2, reminder ×2, shopping tables) — append only.
- Not built yet: moving a task to another day.

INIT (FIRST RUN ONLY — skip if `<APP_DIR>` already holds a Flutter project)
Deliver infrastructure + ONE screen: `Scaffold(backgroundColor: AppColors.background)` with centered `hello` (text, 16, w400). No features, screens, models or design-system widgets beyond that.
1. `flutter --version` (3.41+/3.11+). If `<APP_DIR>` has a project, STOP and ask.
2. `flutter create --org <ORG> --project-name <PACKAGE_NAME> --platforms android,ios,web --empty <APP_DIR>`; delete sample code and `test/widget_test.dart`.
3. `flutter pub add flutter_riverpod sqflite sqflite_common_ffi_web path flutter_localizations --sdk=flutter intl`; `flutter pub add dev:sqflite_common_ffi`; `dart run sqflite_common_ffi_web:setup`.
4. `analysis_options.yaml`, `l10n.yaml`, ARB files with `appTitle` + `hello`, fonts in `assets/fonts/` + pubspec.
5. `app_colors.dart` + `app_theme.dart` complete.
6. TDD: `test_ids_test.dart` -> `test_ids.dart` + `test_id.dart`.
7. TDD: `open_test_database.dart` + `app_database_test.dart` (user_version == last migration, `app_meta(key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)` exists, foreign keys ON, migrations ascending and only missing ones on upgrade, `close()`), then `lib/core/db/*` with one migration creating `app_meta`.
8. TDD: `home_page_test.dart` (IDs `home.page` + `home.hello_text` found once, text from l10n, background color), then `home_page.dart`, `app.dart`, `main.dart` (`ProviderScope(child: App())`). Hello screen does not open the DB.
9. `.gitkeep` in `lib/core/state/`, `lib/core/widgets/`, `test/support/builders/`, repo-root `tasks/todo/`, `tasks/done/`.
10. Android label + iOS `CFBundleDisplayName` = APP_NAME.
11. Format, analyze, test until green. Then 1-2 sentence summary and ask: "Do you want me to start the app?"

CHARTS (ONLY WHEN IS_CHARTS_NEEDED: true)
- Packages: `syncfusion_flutter_charts` (+ `_sliders`, `_core` for slider theme, `_gauges` for gauges, `intl`). Commercial license (free under Community License) — tell the user once. No fl_chart, no WebView ECharts, no Syncfusion palettes.
- `lib/charts/`: `chart_colors.dart`, `chart_style.dart`, `<name>_data.dart` (typed data + pure derived series, test-first), `<name>_chart.dart`.
- `ChartColors`: primary/up = primary, down = danger, text, muted, border, surface, surfaceHover, inactive = slate600, `series = [primary, sky400, orange400, violet400, pink400, yellow400, slate300]` (fixed order; >7 -> "Other" in inactive), `fontFamily = 'Inter'`.
- `chart_style.dart`: `chartLabelStyle` (muted 12 Inter), `chartValueAxisExtent = 44`, `compactFormat`, `niceRange(lo, hi, {ticks = 5})` (1/2/5/10 x magnitude step), `categoryAxis(...)`, `valueAxis(...)` (always `labelsExtent: chartValueAxisExtent`), `chartTrackball()`, `ChartLegendItem`.
- Style: `SfCartesianChart(margin: zero, plotAreaBorderWidth: 0)`, transparent bg. Category axis: border line 1, no ticks/grid, `edgeLabelPlacement.shift`, `labelIntersectAction.hide`. Value axis: no line/ticks, dashed grid `[4,4]` border, compact numbers, right side for financial. Trackball: singleTap, groupAllPoints, muted dashed line, hideDelay 3000, tooltip surface + border 1 + text 12. Custom legend (`Wrap(spacing: 12)`, 12x8 rounded swatch, tap toggles, hidden for single series).
- Series: `SplineSeries` width 2 (indicators 1.5), no markers; `SplineAreaSeries` gradient alpha 0.35 -> 0 + border 2; Column/Bar top radius 4, width 0.8, spacing 0.2, up/down via `pointColorMapper`; `CandleSeries(bullColor: up, bearColor: down, enableSolidCandles: true)`, volume columns alpha 0.5; `DoughnutSeries(innerRadius: '55%', radius: '80%', strokeColor: surface, strokeWidth: 2)`; `SfRadialGauge` track surfaceHover, progress primary. Delta text primary if >= 0 else danger.
- Gotchas: compute price axis min/max yourself with `niceRange` (default includes zero) and recompute on range change; multi-panel = stacked charts in a Column (flex 3/1) with identical `labelsExtent` on the same side; sync with one index-based `SfRangeSelector` (default last 50%) updating every `CategoryAxisController`; toggle series by including/excluding them (`initialIsVisible` is read once); derive series once (`late final`), never in mappers or `build`; use `CategoryAxis` with formatted dates for trading data.
- Layout: chart inside `AppCard` (figure 24 w600 + delta in `aside`), height `max(min, screenHeight * ratio)` (hero 0.55/320, secondary 0.4/256, sparkline 64), `Column(spacing: 8)` legend -> panels -> selector (40). `Semantics(label:)` + test IDs on chart, legend items, selector. > 2000 points: `FastLineSeries`, no animation.
- Docs: https://help.syncfusion.com/flutter/cartesian-charts/overview, https://pub.dev/documentation/syncfusion_flutter_charts/latest/, gallery https://flutter.syncfusion.com/. Installed package source in the pub cache wins over docs.

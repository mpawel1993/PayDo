# Additional requests and decisions (replay guide)

Purpose: everything needed to rebuild PayDo from scratch that is NOT already written in the other files of `tasks/done/`:
requests that were typed straight into the terminal, and the decisions taken where a task file was ambiguous or contradicted another one.
Together with `CLAUDE.md` (copy of `claude-code/flutter-init-prompt.md`) and the task files below, replaying the steps in order gives the same app.

Every step follows the CLAUDE.md rules: model -> failing tests -> minimal code -> refactor; test IDs on everything; strings in both ARB files (pl, en);
SQLite only (append a migration, never edit one); `dart format -l 140 .` + `flutter analyze` + `flutter test` green; never run the app without asking.
Every task ends with: "Remember about rules first of all model then write tests and only then write actual code".

---

## 1. Replay order

| #  | Source                                         | What it delivers                                                                   |
|----|------------------------------------------------|------------------------------------------------------------------------------------|
| 0  | `CLAUDE.md` INIT section                       | Flutter project in `mobile/`, theme, DB, l10n, test IDs, hello screen              |
| 1  | `add-navigation.md` + section 2.1              | Bottom navigation, settings page with language switch                              |
| 2  | `bills-page.md` + section 2.2                  | Bills page (month pager) + bill templates page                                     |
| 3  | `bills-fixes.md` + section 2.3                 | Swipe direction, due date per bill, payment date, overdue notifications, Zakupy tab |
| 4  | `bills-next-fix.md` + section 2.4              | Optional due day on templates, edit template, yes/no confirmations                 |
| 5  | Section 3.1 (terminal)                         | Date refresh at midnight/resume, serialised reminder re-planning                   |
| 6  | `old-templates-fix.md` + section 2.5           | Paid history survives template removal, one-time ("on-demand") bills              |
| 7  | Section 3.2 (terminal)                         | Delete one-time bills, due day on one-time bills                                   |
| 8  | Section 3.3 (terminal)                         | Sky-blue border on one-time bills                                                  |
| 9  | Section 3.4 (terminal)                         | "jednorazowy" tag on one-time bills (`AppTag` widget)                              |
| 10 | `todo-page-start.md` + `todo.excalidraw` + section 2.6 | Todo page: weeks, calendar jump, recurring tasks, optional time            |
| 11 | Section 3.5 (terminal)                         | "Current week" target button                                                       |
| 12 | Section 3.6 (terminal)                         | From–to time range on one-time tasks                                               |
| 13 | Section 3.7 (terminal)                         | From–to time range on recurring tasks                                              |
| 14 | `edit-todo-and-description.md` + section 2.7   | Task descriptions (expandable rows), editing tasks and recurring tasks             |
| 15 | Section 3.8 (terminal)                         | 10 years back in todo and bills                                                    |
| 16 | `todo-enhancments.md` + section 2.8            | One-line week range, task reminders (notifications) with presets                   |
| 17 | Section 3.9 (terminal)                         | Several reminders per task                                                         |
| 18 | Section 3.10 (terminal)                        | Edit one-time bills                                                                |
| 19 | Section 3.11 (terminal)                        | Yellow confirmation when editing tasks                                             |
| 20 | Section 3.12 (terminal)                        | Paid bills and done tasks are read-only                                            |
| 21 | `shopping-poc.md` + `shopping-poc.excalidraw` + section 2.9 | Shopping page: categories, items, to buy / bought, reminders              |
| 22 | Section 3.13 (terminal)                        | Theme setting: system / light / dark (Aura light, gray surface)                    |
| 23 | Section 3.14 (terminal)                        | Property, model-based, fuzz and monkey tests; fixes they found                     |

Section 4 is the reference of how the finished app behaves. Use it to check the result.

---

## 2. Decisions for the existing task files

### 2.1 `add-navigation.md`
- Tabs (final, 4): **Rachunki** (Bills), **Todo**, **Zakupy** (Shopping), **Ustawienia** (Settings). Icons: PrimeIcons `receipt`, `list-check`, `shopping-cart`, `cog`.
- Language: Polish (default) and English, chosen on the settings page, stored in SQLite (`user_settings` table), applied without restart.
  The app shows a background-coloured placeholder until the language is loaded.

### 2.2 `bills-page.md` (+ `bills-mockup.png`)
- Two fixed bill categories, shown as two cards: **Osobiste** (personal) and **Firmowe** (company). On wide screens (>= md) side by side.
- Header: page title "Rachunki", "Szablony" button (opens the templates page), month switcher (‹ "Listopad 2026" ›).
- The pager starts on the current month; reachable window: 12 months back and 12 months ahead; arrows disabled at the ends
  (later extended to 10 years back, see 3.8).
- Bill row: name, checkbox on the right (M1 area in the mockup). Tapping the row or the checkbox toggles paid; paid = muted + strike-through.
- Empty section text: "Brak rachunków. Dodaj szablon." / "No bills. Add a template."
- Templates page: same two category cards; each lists templates and has an inline add field (name, max 60 chars, + button).
  A template starts in the month it was created; it appears in that month and every later month.

### 2.3 `bills-fixes.md`
- Swipe direction (this file wins over `bills-page.md`): swiping **right** shows the previous month, swiping **left** the next month.
- "add in bottom navigation next button called 'rachunki'" was meant as a 4th tab **Zakupy** (Shopping) with only its title; Rachunki already existed.
- Due date: calendar button on the right of each bill row sets the due date for that month (Material date picker). Paying stores the payment moment.
  Row details line: "Termin: 20.11.2026 · Zapłacono: 6.11.2026".
- Overdue (red name and red border): unpaid and the due date has passed (overdue from the day AFTER the due date),
  or unpaid without a due date and the bill's month is over.
- Notifications (local, `flutter_local_notifications`, nothing on web):
  - only unpaid bills that have a due date (own or template default), months from 12 back to 1 ahead;
  - first reminder at 09:00 on the day after the due date, then one per day at a pseudo-random minute between 09:00 and 21:00
    (stable for the same bill and day, so re-planning never moves it), until the bill is marked paid;
  - planned 30 days ahead, at most 60 pending on iOS (platform limit 64) and 400 on Android, earliest kept;
  - re-planned on app start, after every bill/template change, and every new day; the whole schedule is cancelled and replaced;
  - texts pl: title "Nieopłacony rachunek", body "{name} – termin płatności minął {date}. Oznacz rachunek jako opłacony.",
    channel "Przypomnienia o rachunkach" (en: "Unpaid bill" etc.).

### 2.4 `bills-next-fix.md`
- Optional due day on a template: a field-styled "Dzień" button opening a day-of-month picker (1..31 grid, "Bez terminu" clears it).
  The day is clamped to the month length (31 -> 30 Nov, 28/29 Feb). It is the default due date of every month; a per-month due date overrides it.
- Edit template: pencil on the row opens a dialog (name + due day), then a yes/no confirmation
  "Czy na pewno zapisać zmiany w szablonie „{name}”?" (warning colour).
- Delete template: trash, yes/no confirmation "Czy na pewno usunąć szablon „{name}”?" (red Yes).
- Reusable `AppConfirmDialog` (Tak/Nie) and `AppDayPicker` in `lib/core/widgets/`.

### 2.5 `old-templates-fix.md`
- A month shows a bill if its template is active in that month OR that month's bill is paid.
- Removing a template: archived (end month = current month) when it was billed before the current month or any of its bills is paid;
  deleted for good only when it has no history. Paid bills stay visible in their months; unpaid ones disappear from the current month on.
- One-time bill = a template active in exactly one month (start = M, end = M+1) with an explicit `one_off` flag.
  It never shows on the templates page. Added with a "+" in the right of the Osobiste/Firmowe card header:
  dialog "Rachunek jednorazowy" with the month as subtitle, name field, Anuluj / Dodaj.

### 2.6 `todo-page-start.md` (+ `todo.excalidraw`)
- The small box next to "Monday" in the wireframe = a "+" adding a task to that day.
- Bills stay untouched; shared value objects (`CalendarDate`, `YearMonth`) and the midnight-refreshing `todayState` were moved to `lib/core/`
  (import changes only in bills).
- Week = Monday..Sunday. Header: "Todo" title, calendar button, "Powtarzalne" button; week switcher "02.11.2026 – 08.11.2026" with arrows; week pager.
- Window: 52 weeks back (later 10 years, see 3.8), forward up to the week of today + 10 years. Calendar button: Material date picker (year mode for fast travel) -> jumps to that week
  (far jumps jump, neighbours animate).
- Each day is a card titled "Poniedziałek 02.11" with "+" in the header and "Brak zadań" when empty. A new week starts empty.
- Task row: name, optional time line, checkbox; one-time tasks have a trash button (yes/no "Czy na pewno usunąć zadanie „{name}”?").
  Done = muted + strike-through. Timed tasks first by time, then untimed by name.
- Recurring tasks ("gym every Monday"): weekly on one weekday, optional time; page "Zadania powtarzalne" with one card per weekday.
  A recurring task starts on Monday of the week it was created; its occurrences show a "co tydzień" tag (sky blue) and are ticked per date.
  Removing one: archived from today if any occurrence was done (done ones stay), deleted otherwise. Occurrences cannot be deleted from the week view.
- Time is optional (Material time picker, starts at the current time, × clears it).

### 2.7 `edit-todo-and-description.md`
- Optional description (max 500 chars, trimmed, blank = none) on one-time and recurring tasks.
- One dialog for add and edit: name, Od–Do time range, "Opis (opcjonalnie)" multi-line field. Edit titles "Edytuj zadanie" / "Edytuj zadanie powtarzalne", button "Zapisz".
  Clearing the description field removes it.
- A task with a description shows a ▾ chevron after its name; tapping the row expands the description (▴), tapping again collapses.
  On such rows only the checkbox marks done; rows without a description are not expandable and toggle done on tap.
- One-time tasks: ✎ pencil next to the trash (date and done state are kept). Recurring tasks are edited only on the recurring page (change shows in every week).
- Recurring page: each weekday card gets a "+" in its header opening the dialog (subtitle "Co tydzień: Poniedziałek"); the inline add row is gone.
  Rows show name, time range, description (2 lines), ✎ and trash.

---

### 2.8 `todo-enhancments.md`
- Week range ("23.11.2026 – 29.11.2026") never wraps: one line, scaled down (`FittedBox`) when it does not fit between the arrows.
- Reminders on one-time and recurring tasks: one optional preset per task, picked in the task dialog ("Przypomnienie" field with a bell,
  opens a list; × clears it): W chwili rozpoczęcia, 15 / 30 minut, 1 / 2 godziny, 1 dzień, 1 tydzień wcześniej.
  Counted from the start time ("Od"); a task without a time counts from 09:00 of its day. Whole-day leads keep the wall-clock time over DST.
- Stored as TEXT `reminder` (enum name, unknown = none) on `todo_tasks` and `todo_recurring` (migration 11). Rows with a reminder show a small bell.
- Notification: title = task title, body "Zadanie: poniedziałek, 9 listopada, godz. 07:00" (without a time: no "godz."). None on web.
  Done tasks / done occurrences are not reminded; archived recurring tasks stop. Every occurrence of a recurring task is reminded.
- Planning like the bills: 30-day horizon, full re-plan on start, every task change and every new day, one run at a time.
- The notification scheduler moved to `lib/core/notifications/`; each feature has its own Android channel and id range
  (bills 0.., tasks 100000..), so re-planning one never cancels the other. iOS keeps 64 pending notifications in total:
  bills now max 30 (was 60) and tasks max 30 on iOS; Android 250 each (bills was 400).

### 2.9 `shopping-poc.md` (+ `shopping-poc.excalidraw`)
- The task says "todo page" in its first line; it means the Shopping page. "Payed" = "Bought" (the task says so). Bills and todo files are not touched:
  shopping has its own reminder presets, field button (new core `AppFieldButton`, a copy of todo's `TaskFieldButton`) and reminder dialog.
- Wireframe header "To Buy / Payed" = a switch next to the title: "Do kupienia" / "Kupione" (selected one filled). Boxes in rows = checkbox (+ buttons).
- Categories: "Spożywcze", "Drogeria", "Dom", "Inne" seeded by migration 12 (name NULL + `preset`, shown in the app language until renamed).
  Each category has a different colour out of 8 (emerald, sky, orange, violet, pink, yellow, red, slate); its items' rows have a border in that colour.
  New category: "Dodaj kategorię" at the end of "Do kupienia" (hidden when all 8 colours are taken), dialog with name (≤ 40) and the free colours.
  Card header: "+" (new item), ✎ (rename / recolour, yellow yes/no "Czy na pewno zapisać zmiany w kategorii „{name}”?"),
  trash (red yes/no "Czy na pewno usunąć kategorię „{name}” razem z jej produktami?"; its items are deleted).
- Items: name ≤ 80, optional due date (Material date picker, from today), reminders only with a due date (the field appears after picking one;
  clearing the date clears them). Row: name, "Termin: 20.11.2026", bell when reminded, ✎, trash, checkbox. Edit = yellow yes/no, delete = red yes/no.
- Ticking (checkbox or row tap) does not move the item: it stays in "Do kupienia" struck through, read-only (✎ disabled), with an → arrow;
  the arrow moves it to "Kupione". "Kupione" lists only categories with bought items ("Nic jeszcze nie kupiono" when none), no category buttons;
  unticking a bought item puts it back to "Do kupienia". Status stored as TEXT `toBuy` / `checked` / `bought`.
- Reminders ("similar to todo", but items have a date, not a time): any of W dniu terminu, 1 dzień, 2 dni, 1 tydzień wcześniej, at 09:00.
  Notification: title = item name, body "Kup do: piątek, 20 listopada". Items ticked or bought are not reminded. Own Android channel and id range
  200000..; 30-day horizon, re-planned on start, every change and every new day, one run at a time. iOS: max 4 (bills 30 + tasks 30 + 4 = 64), Android 250.

## 3. Requests typed in the terminal (not in any task file)

### 3.1 Stale date and overlapping reminders
"Fix: (1) the app keeps yesterday's date/month when it stays open past midnight; (2) quick paid/unpaid toggles start overlapping reminder re-plans."
- `todayState` re-reads the clock at the next local midnight (timer) and the app shell invalidates it when the app resumes (timers stall while suspended).
  Current month, billing window and reminders derive from it. A new day keeps the selected month; a new month selects the new current month.
- The bills pager looks the page index up in the current window (the window moves with a new month).
- `BillRemindersService.reschedule()` runs one call at a time (each reads the DB when it starts, the last one wins; a failed call does not block the next).

### 3.2 Delete one-time bills, due day on one-time bills
"Add option to delete one-time bills; also, like in templates, let me set a due date and get the overdue notification."
- One-time bill rows get a red trash button with yes/no "Czy na pewno usunąć rachunek „{name}”?" (deletes the bill and its payment).
  Template bills have no trash on the bills page; the facade refuses to delete a non-one-time bill (`NotAOneOffBill`).
- The one-time bill dialog gets the same optional "Dzień" due-day picker as templates; the due date shows under the name and reminders work as for any bill.
- Requires the explicit `one_off` column (migration 6) because an archived one-month template looks the same.

### 3.3 Different colour for ad hoc bills
"Please add some kind of different color to ad hoc bill."
- One-time bill rows have a sky-blue border (`AppColors.info`); an overdue one-time bill keeps the red border.

### 3.4 "jednorazowy" tag
"Add also small 'jednorazowy' tag."
- `AppTag` widget (`lib/core/widgets/app_tag.dart`, PrimeReact `<Tag>`: radius 6, 12 w500 text in the colour, 16% tint background, default primary).
- One-time bills show `AppTag("jednorazowy" / "one-time", info)` right after the name; long names ellipsize, the tag stays visible.

### 3.5 Go to the current week
"Add on the left side of calendar and 'Powtarzalne' a small target icon to navigate instantly to the current week."
- PrimeIcons `bullseye` button left of the calendar button; disabled (grey) while the current week is shown; jumps back from any week.

### 3.6 From–to time on one-time tasks
"When adding a new item to the todo list I can choose an hour, but I want from–to also."
- Optional start "Od" and optional end "Do"; "Do" appears once "Od" is set and its picker starts one hour after the start.
  An end not after the start is ignored; clearing "Od" clears "Do". Row shows "10:00 – 11:30". Validated in the domain (`InvalidTimeRange`).

### 3.7 From–to time on recurring tasks
"Yes, add range to recurring tasks too."
- Same rules as 3.6 for recurring tasks; the from/to pair is one shared widget (`TaskTimeRangeFields`). Occurrences show the range.

### 3.8 10 years of history
"Change the backward range to 10 years for tasks and bills."
- Todo: from the week of today − 10 years to the week of today + 10 years; the calendar offers exactly that date range
  (29 February maps to 28 February in a common year).
- Bills: 120 months back, still 12 months ahead.
- Overdue notifications still cover only the last 12 months of bills (otherwise a long-forgotten bill would remind every day).
- Performance was checked: the pager builds only the visible page, week/month queries are tiny, so the longer range costs nothing noticeable.

---

### 3.9 Several reminders per task
"Please add possibility of adding few reminders like week before, day before and in start for example."
- A task (one-time or recurring) takes any number of the presets from 2.8; each gives its own notification.
- The reminder list ticks/unticks presets with checkboxes, then "Zapisz" / "Anuluj" (cancel keeps the previous choice); × clears all.
  The field lists the chosen ones in preset order: "W chwili rozpoczęcia, 1 dzień wcześniej, 1 tydzień wcześniej" (wraps when long).
- Storage stays in the `reminder` TEXT column of migration 11 (no new migration): comma-separated names in preset order,
  e.g. `atStart,day1,week1`; a single name (as stored before) still reads, unknown names are skipped.

### 3.10 Edit one-time bills
"In Rachunki in ad hoc bill I don't have possibility to edit the bill, please add it."
- One-time bill rows get a ✎ button (left of the trash) opening the one-time bill dialog prefilled: "Edytuj rachunek jednorazowy",
  month, name, due day, "Zapisz". Template bills still have no edit/trash on the bills page (they are edited on the templates page).
- Saving stores the name and due day and clears a due date picked with the calendar button for that month, so the day in the dialog
  is the one that applies; the payment stays. The dialog prefills the day of the current due date. Reminders re-plan.
  The facade refuses a non-one-time bill (`NotAOneOffBill`).
- Follow-up request: "When I edit the bill I don't have yellow notification that I'm trying to edit ad hoc bill."
  Like template edits, "Zapisz" asks a yellow (warning) yes/no "Czy na pewno zapisać zmiany w rachunku „{name}”?" (old name);
  "Nie" saves nothing.
- Follow-up: "When I edit the due date in an ad-hoc bill (the little calendar icon) I can change it without approval."
  On one-time bills the calendar asks a yellow yes/no after picking: "Czy na pewno zmienić termin rachunku „{name}” na {date}?";
  "Nie" keeps the old due date. Template bills still change at once (quick monthly use).
- With the extra button the name and the "jednorazowy" tag share a `Wrap`: the tag moves under the name when the row is narrow.

### 3.11 Confirm task edits
"Same with todo: when I am editing an existing item I don't have a warning that I'm trying to edit an existing item."
- Saving an edited one-time task (✎ on the week page) asks a yellow (warning) yes/no "Czy na pewno zapisać zmiany w zadaniu „{name}”?";
  a recurring task (✎ on the recurring page) "Czy na pewno zapisać zmiany w zadaniu powtarzalnym „{name}”?" (old name). "Nie" saves nothing.
- Adding a task and ticking done need no confirmation.

### 3.12 Paid bills and done tasks are read-only
"I am able to edit an already paid bill or an already done todo item. Please block it."
- A paid bill (that month): the calendar button (template and one-time bills) and the one-time ✎ are disabled (grey, placeholder colour).
  A done one-time task: ✎ disabled. Unticking makes them editable again. Paying/unpaying, ticking and the trash buttons stay available.
- Recurring tasks stay editable on the recurring page: a done occurrence is one date, not the whole task. Bill templates stay editable
  on the templates page (they shape future months; paid months keep their stored entries).
- The facade enforces it too: `setDueDate` / `updateOneOffBill` throw `BillAlreadyPaid`, `updateTask` throws `TaskAlreadyDone`.
- A disabled button inside a tappable row swallows the tap (`swallowTapsWhen`, `lib/core/widgets/tap_guard.dart`),
  otherwise the tap would fall through and untick the row.

### 3.13 Light theme and theme setting
Request: "please add possiblity to choose theme in setting as a dark, light and sytem, and as a light choose primereact aura with emerland and gray surface".
- Settings page: second section "Motyw" / "Theme" with radios Systemowy / Jasny / Ciemny (System / Light / Dark) under the language.
  Stored in `user_settings` key `theme_mode` (enum name; unknown = default). Default Ciemny, so the app looks as before until changed.
  Systemowy follows the phone's light/dark setting live (`ThemeMode.system`).
- Light palette = PrimeReact Aura light with emerald primary (500) and gray surface: app background gray 100, cards white, borders gray 200,
  text gray 700, muted gray 500, placeholder gray 400, highlight emerald 50 / 700; severities and extra colours one shade darker (500) than dark mode.
  Tokens listed in CLAUDE.md DESIGN SYSTEM.
- Implementation: `AppColors` became a `ThemeExtension` with `dark` and `light` instances read via `context.colors` in every widget
  (all features, bills and todo included, mechanical change only); extra tokens renamed without the shade (`sky400` -> `sky`, `slate300` -> `slate`, ...).
  While settings load, the placeholder uses the phone's brightness.

### 3.14 More tests, monkey tests
Request: "please add a lot of thests with monkey tests also". Test kinds and how to replay them: see CLAUDE.md TESTS.
- Added: property tests (dates, months, weeks, windows, all three reminder planners, week plan, shopping list, validation),
  model-based tests (SQLite vs in-memory fake for bills, todo, shopping), facade fuzz tests (bills, todo, shopping on SQLite),
  the app monkey (4 screen/theme/language configs x 2 seeds x 150 steps by default), page render + accessibility checks in both themes.
- Fixed because the tests found them:
  - Shopping header overflowed on a 360 px phone: the "Do kupienia / Kupione" switch moves under the title below `sm` (next to it from `sm`).
  - Dialog button rows overflowed on a 360 px phone (e.g. "No due date" + "Cancel"): all 9 dialogs use `OverflowBar`.
  - Icon-only buttons announced as unnamed buttons by screen readers: labels merged onto the tappable node (`MergeSemantics`), 25 places;
    tappable bill and shopping rows got a label; the tap guard of disabled buttons is hidden from semantics.
  - Test fakes differed from SQLite: shopping and todo fakes shared one id counter across tables (now per table, like AUTOINCREMENT),
    the bills fake kept empty entries (now removed, like SQLite).
- Found, not changed (bills untouched, not reachable from the UI): `BillsFacade.setPaid` for an unknown template id leaks a SQLite
  foreign-key error; `BillTemplateNotFound` is declared but never thrown.
- Open decision: exact Aura light fails WCAG AA text contrast (white on emerald 500 = 2.5:1, red 500 text = 3.8:1, needs 4.5:1).
  The light-theme contrast checks are skipped until decided (keep exact Aura, or darken light primary/danger, e.g. emerald 700 / red 600).

---

## 4. Reference: the finished app

### Storage (SQLite migrations, in order)
1. `app_meta(key, value)`
2. `user_settings(key, value)` – language, theme_mode (3.13)
3. `bill_templates(id, name, category, start_month, end_month, created_at)`, `bill_payments`
4. `bill_entries(template_id, month, due_date, paid_at)` – replaces `bill_payments` (data copied)
5. `bill_templates.due_day`
6. `bill_templates.one_off`
7. `todo_tasks(id, title, date, time, done, created_at)` + index on date, `todo_recurring(id, title, weekday, time, start_date, end_date, created_at)`,
   `todo_recurring_done(recurring_id, date)`
8. `todo_tasks.end_time`
9. `todo_recurring.end_time`
10. `todo_tasks.description`, `todo_recurring.description`
11. `todo_tasks.reminder`, `todo_recurring.reminder` – comma-separated reminder names (3.9)
12. `shopping_categories(id, name, preset, color UNIQUE, created_at)` + 4 seeded rows,
    `shopping_items(id, category_id → CASCADE, name, due_date, reminder, status, created_at)` + index on category_id (2.9)

Formats: months `yyyymm` INTEGER, dates UTC-midnight epoch ms, times minute of the day, booleans 0/1, payment moment UTC epoch ms.

### Limits
Bill name 60 chars; task title 80 chars; task description 500 chars; shopping category 40 / item 80 chars, 8 categories (one per colour); due day 1..31; weekday 1 (Mon)..7 (Sun).
Pending notifications: bills 30 iOS / 250 Android, tasks 30 iOS / 250 Android, shopping 4 iOS / 250 Android.

### Shared widgets (`lib/core/widgets/`)
`AppPage`, `AppPageHeader`, `AppCard`, `AppCheckbox`, `AppConfirmDialog`, `AppDayPicker`, `AppFieldButton`, `AppIcon`, `AppTag`.
Icons (PrimeIcons, generated from npm `@primeicons/core`): arrow-left, arrow-right, bell, bullseye, calendar, check, chevron-down/left/right/up, clock, cog, list-check,
pencil, plus, receipt, shopping-cart, times, trash.

### Not built (open)
- Todo: tasks cannot be moved to another day, recurring = weekly on one weekday only.

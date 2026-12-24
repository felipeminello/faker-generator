# Fake Generator

Test data for Brazilian developers and QA: a Flutter app that generates and
validates **CPF** and **CNPJ** numbers — including the new **alphanumeric
CNPJ** — one at a time or in lists exported as CSV, JSON or TXT. It also
generates **UUID v4**s, explains **cron** expressions in Portuguese, converts
**Unix timestamps** to dates and back, and has **name**,
**email**, **phone**, **Lorem Ipsum**, **password**, **QR Code** and **image** generators. Everything runs
offline, with one-click copy to the clipboard.

The app is called "Fake Generator" again: it was briefly renamed "Massa de Teste"
(1.3) while it went through App Store review, and the rename was reverted once
the App Store release was dropped (see "Where the app name lives").

Supported targets: **Windows, macOS, Linux, Android, and iOS**.

## Features

The tools are grouped as **CPF e CNPJ** (CPF, CNPJ, Validar),
**Desenvolvimento** (UUID v4, Cron, Timestamp), **Dados cadastrais** (Nome,
E-mail, Telefone, Senha, Cartão, Placa) and **Texto e mídia** (Lorem, QR Code,
Imagem, Vídeo).

- **CPF** — valid Cadastro de Pessoa Física numbers (`Random.secure()`),
  formatted `XXX.XXX.XXX-XX` or as 11 bare digits (**Com pontuação**). Generate
  **1 to 1000** at a time, all distinct; numbers made of one repeated digit
  (`111.111.111-11`) are never produced. **Estado de emissão** picks a unit of
  the federation: the CPF's 9th digit is then its Receita Federal fiscal
  region (8 for SP, 7 for ES/RJ...). A list shows numbered rows — tap one to
  copy it — while **Copiar** copies them all, one per line, and **Exportar**
  saves them as **CSV** (one `cpf` column), **JSON** (an array of strings) or
  **TXT** (one per line) through the platform's "save as" dialog, like the QR
  Code download. Changing the amount or the state regenerates what is on
  screen; the punctuation only changes how it is shown.
- **CNPJ** — valid Cadastro Nacional da Pessoa Jurídica numbers, formatted
  `XX.XXX.XXX/XXXX-XX`, in either format:
  - **Numérico**, the classic 14 digits;
  - **Alfanumérico**, issued since July 2026 (IN RFB 2.229/2024): the first 12
    characters may be uppercase letters too, the 2 check digits stay numeric,
    and every character counts as its ASCII code minus 48 in the modulus 11
    check (`12.ABC.345/01DE-35` is the Receita Federal's example). Generated
    ones always hold at least one letter.

  **Matriz** keeps the head-office order number `0001`; off, the CNPJs are
  branches with a random order number. Amount, punctuation, copy and export
  work as on the CPF page (the CSV column is `cnpj`).
- **Validar** — paste or type CPFs and CNPJs, one per line, with or without
  punctuation; each one is told apart by its length (11 or 14 characters) and
  checked as you type. Lines pasted from a CSV or a JSON array work as they
  are: quotes, commas and brackets around the value, `cpf`/`cnpj` headers and
  bracket-only lines are skipped. Each verdict says what the document is
  (fiscal region of a CPF; format, head office or branch, and root of a CNPJ)
  or what is wrong: the wrong check digits, with the right ones; a single
  repeated digit; characters the document cannot have (letters in a CPF or in
  the check digits); a length that fits neither. A digits-only value one or
  two short that becomes valid with leading zeros — the ones spreadsheets drop
  — gets that as a suggestion. Each valid or corrected value has its own copy
  button. **Colar** replaces the text with the clipboard, **Ver exemplo**
  fills in one value of each kind, and a summary counts the valid and invalid
  ones.
- **UUID v4** — random RFC 4122 version-4 identifiers (generated with
  `Random.secure()`).
- **Cartão** — credit card numbers for payment form tests: the chosen
  **Bandeira** (Visa, Mastercard, Elo, American Express, Hipercard, Diners
  Club, Discover or JCB) sets the prefix (BIN range) and the length, and the
  last digit is the Luhn check digit. Elo BINs that fall inside Visa's "4" are
  never produced as Visa, so every number reads as its own brand only.
  **Com espaços** groups the digits as printed on the card (`4111 1111 1111
  1111`, `3782 822463 10005` for American Express, `3056 930902 5904` for
  Diners). Amount (1 to 1000, all distinct), copy and export work as on the
  CPF page (the CSV column is `cartao`, the file `cartoes-<bandeira>`). The
  numbers belong to no issued card.
- **Placa** — Brazilian vehicle plates in either format: **Mercosul**
  (`ABC1C34`, the default) or **Antiga (cinza)** (`ABC-1234`, with or
  without the hyphen: **Com hífen**). The three letters come from the series
  Denatran allocated to each state (`BFA`–`GKI` and `QSN`–`QSZ` for SP,
  `KMF`–`LVE` and `RIO`–`RKV` for RJ...); **Estado** narrows them to one
  unit of the federation, every series of it equally likely. The table in
  `plate_series.dart` covers `AAA` to `RKV`, from Wikipedia's list (January
  2026); later series are left out until checked. The number runs 0001 to
  9999 (`0000` is never issued), and the Mercosul plate is the old one with
  its second digit as a letter (0 = A … 9 = J), the official conversion — so
  switching formats converts the plates on screen instead of drawing new
  ones. Amount (1 to 1000, all distinct), copy and export work as on the CPF
  page (the CSV column is `placa`, the file `placas-<formato>[-<uf>]`). The
  plates are drawn, not looked up: one may belong to a real vehicle.
- **Nome** — Brazilian full names for registration forms, **Masculino** or
  **Feminino**: a first name — simple or compound (`João Pedro`, `Maria
  Eduarda`) — followed by one family name or, four times in five, two (the
  mother's and the father's). A family name that takes a particle is
  sometimes written with it (`da Silva`, `dos Santos`, `de Oliveira`), and
  always for the ones never written without it (`de Jesus`, `da
  Conceição`, `dos Anjos`); about one man in 25 is `Filho`, `Júnior` or
  `Neto`. The lists in `brazilian_names.dart` hold 240 men's and 237 women's
  first names (common across the generations, from IBGE's census to the
  babies of the 2020s; none in both lists) and 225 family names (Portuguese,
  plus the Italian, German, Japanese and Arab ones frequent in Brazil): about
  12 million combinations per gender with two plain family names, more with
  particles and suffixes. Changing the gender or the amount regenerates the
  names on screen. Amount (1 to 1000, all distinct), copy and export work as
  on the CPF page (the CSV column is `nome`, the file
  `nomes-masculinos`/`nomes-femininos`); tap a row to copy one name. The
  names are drawn, not looked up: one may belong to a real person.
- **E-mail** — email addresses made from the same names as **Nome**, without
  accents, spaces or particles, arranged the way people write theirs
  (`joao.silva`, `silva.joao`, `jsilva`), four in ten with a number at the end
  (a year of birth, or 1 to 99). Pick the domains: **De teste** (the default),
  the `example.com`, `example.net` and `example.org` that RFC 2606 reserves,
  where a message sent by mistake reaches no one; or **Provedores** (Gmail,
  Hotmail, Outlook, Yahoo, iCloud, UOL, BOL, Terra), where the address may be
  someone's. The part before the `@` has 6 to 30 characters, Gmail's limits;
  `_` and `-` only show up at the reserved domains, since Gmail rejects them.
  Changing the domains or the amount regenerates the addresses on screen.
  Amount (1 to 1000, all distinct), copy and export work as on the CPF page
  (the CSV column is `email`, the file `emails-teste`/`emails-provedores`).
- **Telefone** — Brazilian phone numbers, **Celular** (nine digits: a 9, then
  6 to 9) or **Fixo** (eight digits, starting with 2 to 5), with an area code
  (DDD) in use: any of the 67, or one of the picked **Estado**'s (61 counts as
  the Distrito Federal's, though it also serves nearby towns of Goiás).
  **Formato** writes them as `(11) 98765-4321`, `+55 11 98765-4321`,
  `+5511987654321` (E.164, what SMS and WhatsApp APIs take) or `11987654321`,
  without drawing new ones. Amount (1 to 1000, all distinct), copy and export
  work as on the CPF page (the CSV column is `telefone`, the file
  `telefones-<tipo>[-<uf>]`). Brazil reserves no range for fictitious numbers,
  so one may be a real line: do not call or message them.
- **Lorem Ipsum** — placeholder text in the spirit of [lipsum.com](https://lipsum.com/).
  Pick the unit (**parágrafos**, **palavras**, **letras** or **listas**), the
  amount, and whether the text opens with the classic
  "Lorem ipsum dolor sit amet...". Word and letter amounts are exact; changing
  an option regenerates the text on the spot.
- **Senha** — random passwords (`Random.secure()`), 4 to 64 characters
  (default 16). Toggle **Letras maiúsculas (A-Z)**, **Letras minúsculas
  (a-z)**, **Números (0-9)** and **Caracteres especiais**, and pick which
  special characters to use: all 32 ASCII punctuation characters are offered,
  and `` `!@#$%^&*()_+-={}|;:',.<>/?~ `` are selected by default (`[ ] " \` are
  left out, since many sites reject them). Every enabled class contributes at
  least one character. Changing an option regenerates the password on the
  spot; **Gerar nova** makes another one.

  **Recentes** lists the last 10 passwords (tap one to copy it) and can clear
  them. The history survives restarts: it is stored with `shared_preferences`,
  in plain text inside the app's own storage. Tuning the options replaces the
  newest entry instead of adding one per step (so dragging the length slider
  does not flush the history), unless that password was copied.

- **Cron** — a cron schedule editor in the spirit of
  [crontab.guru](https://crontab.guru/). Type an expression and it is explained
  on the spot in Portuguese ("Às 04:05.", "A cada 15 minutos nas horas de 9 a
  17, de segunda-feira a sexta-feira."), with the **next 5 runs** in local
  time. Fields typed or pasted without the space between them are spaced
  out automatically (`*****` → `* * * * *`, `*/5*` → `*/5 *`); numbers and
  names are never split, and `@` shortcuts are left alone. The chips under the
  field (minuto, hora, dia (mês), mês, dia (semana))
  follow the cursor, select that field when tapped, and turn red on the field
  an error points at; the **Referência** card lists `*` `,` `-` `/` plus the
  values the current field accepts (or the `@` shortcuts). **Exemplos** offers
  common schedules, and **Gerar** makes up a random, valid expression.

  The syntax is Vixie cron's, as crontab.guru describes it: names
  (`JAN`–`DEC`, `SUN`–`SAT`), 7 as Sunday, steps no larger than the field,
  `@yearly`/`@annually`/`@monthly`/`@weekly`/`@daily`/`@midnight`/`@hourly`/`@reboot`,
  and `5/15` (every 15 from 5) as an extension. When both day of month and day
  of week are restricted the job runs on days matching **either** — unless one
  of them starts with `*`, and then **both** must match; the description and
  the next runs follow that rule. Dates that never exist (`0 0 30 2 *`) are
  flagged.
- **Timestamp** — a Unix timestamp converter, both ways, in the spirit of
  [epochconverter.com](https://www.epochconverter.com/). One field takes
  whatever is pasted or typed and tells what it is under the field:
  timestamps by their number of digits (up to 11 are **seconds**, 12–14
  **milliseconds**, 15–17 **microseconds**, 18–19 **nanoseconds**; negative
  ones and fractions like Python's `1700000000.5` too), or dates as **ISO
  8601**/SQL (`2026-11-27T13:30:00Z`, `2026-11-27 10:30`), Brazilian
  (`27/11/2026 10:30`, `27/11/2026, às 10h30`), long-form Portuguese
  (`27 de novembro de 2026`), **HTTP/RFC 2822** (`Fri, 27 Nov 2026 13:30:00
  GMT`) or JavaScript's `Date.toString()`. Quotes and a trailing comma from
  JSON/CSV are ignored, and every format the page shows reads back. A date
  without an offset is read in local time, or in **UTC** with the choice that
  shows up under the field (it sticks for the next dates); dates that do not
  exist are explained ("O dia 31 não existe em fevereiro de 2026...").

  The result lists, each with its own copy button: seconds, milliseconds and
  microseconds; local time (with the zone, `UTC-03:00`), UTC, long form
  ("terça-feira, 14 de novembro de 2023, às 19:13:20"), relative to now ("há 3
  anos", with the exact difference), ISO 8601 in UTC and with the local
  offset, SQL, HTTP-date, and weekday, day of the year and ISO week. A live
  clock at the top shows the current timestamp, ticking while the page is
  shown; **Agora** converts it, **Colar** pastes, the calendar button in the
  field picks a date and time, and the empty page offers one example of each
  kind. "Local" is the device's zone, with its history (an old date gets the
  offset of its time, daylight saving included); other zones are not
  offered, since they would need the IANA database.
- **QR Code** — type a text, link, Wi-Fi string, e-mail or phone and the code
  is drawn as you type, black on white with the standard 4-module quiet zone.
  Pick the error correction level (**L** ~7%, **M** ~15%, **Q** ~25%, **H**
  ~30%); the code grows to the smallest version (1–40) that fits, and the line
  under it shows version, size in modules and bytes. Text too long for the
  level (over 2,953 bytes at L down to 1,273 at H) is flagged instead of drawn.
  Accented text is written as UTF-8 behind an ECI header, so scanners do not
  read "ç" as "Ã§". **Gerar** makes up a sample content (link, Wi-Fi, e-mail,
  phone or text). Instead of **Copiar**, this page has **Download**: it saves
  the code as a **512×512 PNG** (black on white, quiet zone included) through
  the platform's "save as" dialog — a file dialog on desktop, the system
  document picker on Android/iOS — and a snack bar says where it went.
  Encoding uses the pure-Dart [`qr`](https://pub.dev/packages/qr) package; the
  preview is a `CustomPainter`, and the PNG is written pixel by pixel in Dart
  (no anti-aliasing), so it does not need the rendering engine.

  On macOS the sandbox only lets the app write where the user chose with the
  `com.apple.security.files.user-selected.read-write` entitlement, present in
  both `macos/Runner/DebugProfile.entitlements` and `Release.entitlements`.

- **Imagem** — colorful, psychedelic test images (uploads, layouts,
  placeholders) of any size from 1×1 to 4096×4096 pixels, **1024×768** by
  default. Type the **Largura** and **Altura**, or pick a common size
  (1024×768, 800×600, 1280×720, 1920×1080, 1080×1080, 1080×1920); **Inverter**
  swaps them. **Gerar** draws a new picture from a random seed; resizing keeps
  the picture and redraws it at the new proportions. The page shows a preview
  (at most 480 px on the longer side) and **Download** saves the PNG at the
  full size, named `imagem-<largura>x<altura>.png`, through the same "save as"
  dialog as the QR Code.

  The picture is drawn pixel by pixel by `PsychedelicRecipe`: the seed picks a
  swirl around a random center, a kaleidoscope of 3–8 mirrored slices (half
  of the time), a two-pass sine domain warp, and a plasma of three plane waves
  plus a circular one, which a cosine palette with the RGB phases a third of a
  turn apart turns into rainbow bands. Coordinates are relative to the longer
  side, so the preview and the PNG show the same picture. The full-size PNG
  is rendered in another isolate (`Isolate.run`), since 4096×4096 takes
  seconds; PNG encoding is shared with the QR Code (`lib/shared/data/png.dart`).

- **Vídeo** — animated psychedelic test videos (uploads, players,
  conversions). Pick the **Proporção** — 16:9 (1920×1080), 9:16 (1080×1920),
  4:5 (1080×1350), 1:1 (1080×1080), 4:3 (1440×1080) or 21:9 (2560×1080) —, the
  **Duração** (1 to 60 seconds, 5 by default) and the **Formato** (MOV,
  MP4 or AVI). Before generating, the page shows how long it should take and how big
  the file should be (the typical size and the range 80% of videos fall in,
  since busier pictures take more bytes). **Gerar** renders the video with a
  live preview and a progress bar (**Cancelar** stops it); then it plays in
  the app (play/pause, seek, on repeat) and **Download** saves it, named
  `video-<largura>x<altura>-<n>.<mov|mp4|avi>` and opening the dialog in the folder
  of the last save, as images do. Switching MOV/MP4/AVI repacks the video on
  screen without rendering it again.

  Each frame is the image generator's `PsychedelicRecipe` moved along by a
  `PsychedelicFrame` (turn, breathing swirl, drifting center, flowing waves,
  spreading rings, cycling colors) that `PsychedelicMotion` draws from the
  same seed; every movement goes round a whole number of times, so the video
  loops without a jump. A timecode (`mm:ss.ff`) is drawn at the bottom left.
  Frames are rendered at half resolution and scaled up (the picture is all
  smooth gradients, and rendering is most of the cost), in parallel isolates
  (one per core but one), encoded by a pure-Dart baseline JPEG encoder
  (`lib/shared/data/jpeg.dart`, 4:2:0, quality 75) and packed at 30 fps as
  Motion JPEG in a QuickTime (`.mov`), MP4 or AVI container
  (`video_container.dart`). The MP4 describes the frames as MPEG-4 visual
  samples of object type 0x6C (JPEG), as ffmpeg does: QuickTime, VLC and
  ffmpeg play it, browsers do not (they only take H.264 and similar in MP4,
  which would need a native encoder per platform, so it is not offered). The whole file stays in memory while the app
  is open, which is why the length is capped at a minute. The time estimate
  starts from a calibrated speed per core and is corrected by the speed each
  generation measures; the size estimate comes from the bits per pixel of 40
  random pictures (0.8 typical, 0.47–1.2 for 80% of them).

Each generator has an empty state, **Gerar / Gerar novo**, **Copiar** (or
**Download**, for QR Codes, images and videos; plus **Exportar**, for CPFs and CNPJs), and
**Limpar** actions. On the CPF and CNPJ pages, generating scrolls the list
into view.

The layout is responsive (`lib/shared/presentation/responsive.dart`), with
breakpoints at 600 and 840 logical pixels (Material 3's compact and expanded
window sizes):

| | Expanded (≥ 840: desktop, large tablet) | Medium (600–840) | Compact (< 600: phone) |
| --- | --- | --- | --- |
| Navigation | side panel listing every tool under its section title (`NavigationDrawer`, rows up to 56 pixels tall, picked from the window's height so all of them fit without scrolling: 35 at 1280×720, never under 32; on touch platforms never under 44, so a landscape iPad scrolls) | scrollable `NavigationRail` | `NavigationBar` with CPF, CNPJ, Validar and **Mais**, which opens the other tools, by section, in a bottom sheet |
| Page padding | 32 (24 in two panes) | 32 | 16 |
| Actions | the buttons share one row | the buttons share one row | **Gerar** (or **Colar**) takes a full-width row of its own, with the other buttons below it |
| Generated value | `headlineSmall` | `headlineSmall` | `titleMedium`, scaled down to fit a 36-character UUID |

On landscape windows (16:9 monitors and laptops) every tool is laid out in
**two panes** (`lib/shared/presentation/two_pane_layout.dart`) once the page —
the area beside the navigation — is at least 880 pixels wide and 400 tall:
the header, the options and the actions on the left (360–480 pixels wide,
the actions pinned at its foot), and the result on the right, filling the
window's height. The whole is centered and at most 1440 pixels wide.

Alerts (snack bars: "Copiado", "Imagem salva em…") never cover the page:
every page sits on top of a 64-pixel strip (`lib/shared/presentation/alert_footer.dart`)
where they show, floating, centered on the page and at most 640 pixels
wide. The page has its own `ScaffoldMessenger`, so on desktop the alerts
stay under the page and the side navigation keeps the window's full height;
on phones the strip sits just above the bottom bar.

| Tool | Left pane | Right pane |
| --- | --- | --- |
| CPF, CNPJ | notice + options | the list, as tall as the window |
| Validar | the text field, filling the pane | count of valid/invalid + one verdict per line |
| UUID v4, Senha | header (+ options) | the value, centered in a full-height card |
| Cron | description + expression editor | next runs + the reference of the field being edited |
| Timestamp | clock + input + time zone | the formats (Unix and dates side by side from 760 pixels) or the examples |
| Lorem | options | the text, scrolling inside its card, with the counts under it |
| QR Code, Imagem | text or size options | the preview, as large as the pane allows (QR Code up to 560 pixels, image up to 720) |
| Vídeo | options, with the estimate pinned above the actions | the player (or the progress), as large as the pane allows, with its controls under it |

Four buttons (CPF and CNPJ: Gerar, Copiar, Exportar, Limpar) do not fit one
row of the narrow left pane, so `GeneratorActions` stacks them there as on a
phone.

## Architecture

The app follows the **BLoC pattern** (see [CLAUDE.md](CLAUDE.md)). Each feature
is split into `presentation/` → `bloc/` → `data/` layers; widgets dispatch
events and render state, and never touch repositories directly.

## Project structure

```
lib/
├── main.dart                      # MultiRepositoryProvider + MultiBlocProvider, MaterialApp
├── home/
│   └── presentation/
│       └── home_page.dart         # Shell: tools by section; side panel, rail or bottom bar + "Mais"
├── shared/
│   ├── data/
│   │   ├── portuguese_dates.dart  # Month and weekday names, twoDigits (cron, timestamp)
│   │   ├── save_file.dart         # SaveFile: the "save as" dialog, replaceable in tests
│   │   ├── png.dart               # PNG encoder (pure Dart: zlib + CRC32, Sub filter), grayscale or RGB
│   │   ├── jpeg.dart              # Baseline JPEG encoder (pure Dart: 4:2:0, AAN DCT, Annex K tables)
│   │   ├── export_format.dart     # CSV / JSON / TXT encoding of a list
│   │   └── list_export_repository.dart # Saves a list via file_picker's "save as" + ExportStatus
│   └── presentation/
│       ├── generator_view.dart    # One-value generator UI (UUID)
│       ├── list_generator_view.dart # List generator UI (CPF, CNPJ, Nome, E-mail, Telefone, Cartão, Placa): options, list, actions
│       ├── generator_actions.dart # Gerar/Copiar/Limpar bar (Copiar replaceable, extra action), stacked when compact
│       ├── value_list_card.dart   # Empty state, one value in large type, or a numbered list
│       ├── export_button.dart     # "Exportar" menu (CSV/JSON/TXT) + saved/failed snack bar
│       ├── count_field.dart       # Amount field with -/+ steppers (CPF, CNPJ, Nome, E-mail, Telefone, Cartão, Placa, Lorem)
│       ├── feature_header.dart    # Icon, title and description atop a page
│       ├── test_data_notice.dart  # "Só para testar software" notice on the CPF/CNPJ, name, email, phone, card and plate pages (guideline 5)
│       ├── responsive.dart        # Compact/expanded breakpoints + page padding helpers
│       ├── two_pane_layout.dart   # Landscape layout: options + actions left, result right (page ≥ 880 px)
│       ├── alert_footer.dart      # Strip at the foot of every page where its snack bars show
│       ├── monospace.dart         # Monospace text style (passwords, cron, documents)
│       └── copy_to_clipboard.dart # Clipboard copy + confirmation snack bar
├── uuid/
│   ├── bloc/                      # UuidBloc, UuidEvent, UuidState
│   │   ├── uuid_bloc.dart
│   │   ├── uuid_event.dart
│   │   └── uuid_state.dart
│   ├── data/
│   │   ├── uuid_model.dart
│   │   └── uuid_repository.dart
│   └── presentation/
│       └── uuid_page.dart
├── cpf/
│   ├── bloc/                      # CpfBloc, CpfEvent, CpfState
│   │   ├── cpf_bloc.dart
│   │   ├── cpf_event.dart
│   │   └── cpf_state.dart
│   ├── data/
│   │   ├── cpf_model.dart         # Digits, formatting, fiscal region
│   │   ├── cpf_repository.dart    # generate()/generateMany() by state, checkDigits()
│   │   └── uf.dart                # The 27 units of the federation + their fiscal regions
│   └── presentation/
│       ├── cpf_page.dart          # Bloc wiring + export snack bar
│       └── cpf_options.dart       # Amount, state, punctuation
├── cnpj/
│   ├── bloc/                      # CnpjBloc, CnpjEvent, CnpjState
│   │   ├── cnpj_bloc.dart
│   │   ├── cnpj_event.dart
│   │   └── cnpj_state.dart
│   ├── data/
│   │   ├── cnpj_kind.dart         # Numérico / Alfanumérico
│   │   ├── cnpj_model.dart        # Root, branch, kind, formatting
│   │   └── cnpj_repository.dart   # generate()/generateMany(), alphanumeric checkDigits()
│   └── presentation/
│       ├── cnpj_page.dart         # Bloc wiring + export snack bar
│       └── cnpj_options.dart      # Format, amount, head office, punctuation
├── credit_card/
│   ├── bloc/                      # CreditCardBloc, CreditCardEvent, CreditCardState
│   │   ├── credit_card_bloc.dart
│   │   ├── credit_card_event.dart
│   │   └── credit_card_state.dart
│   ├── data/
│   │   ├── card_brand.dart        # Brands: BIN ranges, length, digit groups
│   │   ├── credit_card_model.dart # Brand, digits, grouped formatting
│   │   └── credit_card_repository.dart # generate()/generateMany() by brand, Luhn checkDigit()
│   └── presentation/
│       ├── credit_card_page.dart  # Bloc wiring + export snack bar
│       └── credit_card_options.dart # Brand, amount, spacing
├── name/
│   ├── bloc/                      # NameBloc, NameEvent, NameState
│   │   ├── name_bloc.dart
│   │   ├── name_event.dart
│   │   └── name_state.dart
│   ├── data/
│   │   ├── brazilian_names.dart   # Men's and women's first names, family names, particles, suffixes
│   │   ├── name_gender.dart       # Masculino / Feminino
│   │   ├── name_model.dart        # First name, family names, suffix, full name
│   │   └── name_repository.dart   # generate()/generateMany() by gender, combinations()
│   └── presentation/
│       ├── name_page.dart         # Bloc wiring + export snack bar
│       └── name_options.dart      # Gender (+ how many combinations), amount
├── email/
│   ├── bloc/                      # EmailBloc, EmailEvent, EmailState
│   │   ├── email_bloc.dart
│   │   ├── email_event.dart
│   │   └── email_state.dart
│   ├── data/
│   │   ├── email_domain.dart      # De teste (RFC 2606) / Provedores: domains and separators
│   │   ├── email_model.dart       # Local part + domain
│   │   └── email_repository.dart  # generate()/generateMany() from NameRepository's names, plain()
│   └── presentation/
│       ├── email_page.dart        # Bloc wiring + export snack bar
│       └── email_options.dart     # Domains, amount
├── phone/
│   ├── bloc/                      # PhoneBloc, PhoneEvent, PhoneState
│   │   ├── phone_bloc.dart
│   │   ├── phone_event.dart
│   │   └── phone_state.dart
│   ├── data/
│   │   ├── area_codes.dart        # The 67 DDDs by state
│   │   ├── phone_kind.dart        # Celular / Fixo
│   │   ├── phone_format.dart      # Nacional, Internacional, E.164, Só dígitos
│   │   ├── phone_model.dart       # Area code + subscriber's number, written in each format
│   │   └── phone_repository.dart  # generate()/generateMany() by kind and state
│   └── presentation/
│       ├── phone_page.dart        # Bloc wiring + export snack bar
│       └── phone_options.dart     # Kind, amount, state, format
├── license_plate/
│   ├── bloc/                      # LicensePlateBloc, LicensePlateEvent, LicensePlateState
│   │   ├── license_plate_bloc.dart
│   │   ├── license_plate_event.dart
│   │   └── license_plate_state.dart
│   ├── data/
│   │   ├── plate_format.dart      # Mercosul / Antiga (cinza)
│   │   ├── plate_series.dart      # Letter series allocated to each state (AAA–RKV)
│   │   ├── license_plate_model.dart # Series + number, old and Mercosul spelling
│   │   └── license_plate_repository.dart # generate()/generateMany() by state
│   └── presentation/
│       ├── license_plate_page.dart # Bloc wiring + export snack bar
│       └── license_plate_options.dart # Format, amount, state, hyphen
├── validator/
│   ├── bloc/                      # ValidatorBloc, ValidatorEvent, ValidatorState
│   │   ├── validator_bloc.dart
│   │   ├── validator_event.dart
│   │   └── validator_state.dart
│   ├── data/
│   │   ├── document_validation.dart # Verdict: type, problem, explanation, suggestion, details
│   │   └── validator_repository.dart # CPF/CNPJ detection and checks, CSV/JSON lines, example
│   └── presentation/
│       ├── validator_page.dart    # Bloc wiring
│       └── validator_view.dart    # Text field, summary, verdicts, Colar/Ver exemplo/Limpar
├── lorem/
│   ├── bloc/                      # LoremBloc, LoremEvent, LoremState
│   │   ├── lorem_bloc.dart
│   │   ├── lorem_event.dart
│   │   └── lorem_state.dart
│   ├── data/
│   │   ├── lorem_model.dart
│   │   ├── lorem_repository.dart
│   │   └── lorem_unit.dart        # Unit enum (parágrafos/palavras/letras/listas) + ranges
│   └── presentation/
│       ├── lorem_page.dart        # Bloc wiring
│       └── lorem_view.dart        # Options + result UI
├── password/
│   ├── bloc/                      # PasswordBloc, PasswordEvent, PasswordState
│   │   ├── password_bloc.dart
│   │   ├── password_event.dart
│   │   └── password_state.dart
│   ├── data/
│   │   ├── password_charset.dart  # Character classes (A-Z, a-z, 0-9, special) + labels
│   │   ├── password_options.dart  # Length, enabled classes, chosen special characters + limits
│   │   ├── password_model.dart
│   │   ├── password_repository.dart         # Generation (Random.secure)
│   │   └── password_history_repository.dart # Last 10 passwords, via shared_preferences
│   └── presentation/
│       ├── password_page.dart     # Bloc wiring
│       ├── password_view.dart     # Options + result UI
│       └── recent_passwords.dart  # "Recentes": bottom sheet on phones, dialog on desktop
├── qr_code/
│   ├── bloc/                      # QrCodeBloc, QrCodeEvent, QrCodeState
│   │   ├── qr_code_bloc.dart
│   │   ├── qr_code_event.dart
│   │   └── qr_code_state.dart
│   ├── data/
│   │   ├── qr_code_level.dart     # Error correction levels L/M/Q/H + byte limits
│   │   ├── qr_code_model.dart     # Encoded modules + QrCodeTooLongException
│   │   ├── qr_code_repository.dart # encode() (qr package, UTF-8 + ECI), random() samples
│   │   ├── qr_code_png.dart       # 512×512 black-on-white pixels → shared PNG encoder
│   │   └── qr_code_download_repository.dart # Saves the PNG via file_picker's "save as"
│   └── presentation/
│       ├── qr_code_page.dart      # Bloc wiring
│       ├── qr_code_view.dart      # Text field, level selector, preview
│       └── qr_code_painter.dart   # CustomPainter: modules + quiet zone
├── image_generator/
│   ├── bloc/                      # ImageGeneratorBloc, ImageGeneratorEvent, ImageGeneratorState
│   │   ├── image_generator_bloc.dart
│   │   ├── image_generator_event.dart
│   │   └── image_generator_state.dart
│   ├── data/
│   │   ├── image_size.dart        # 1..4096 limits, 1024×768 default, common sizes
│   │   ├── generated_image_model.dart # Width, height, seed + file name
│   │   ├── psychedelic_recipe.dart # The algorithm: swirl, kaleidoscope, warp, plasma, cosine palette
│   │   ├── image_generator_repository.dart # generate() (random seed), preview(), renderPng()
│   │   └── image_download_repository.dart # Renders in an isolate, saves via file_picker's "save as"
│   └── presentation/
│       ├── image_generator_page.dart # Bloc wiring + download snack bar
│       └── image_generator_view.dart # Size fields, common sizes, preview
├── video_generator/
│   ├── bloc/                      # VideoGeneratorBloc (generation, playback clock, download), events, state
│   │   ├── video_generator_bloc.dart
│   │   ├── video_generator_event.dart
│   │   └── video_generator_state.dart
│   ├── data/
│   │   ├── video_aspect.dart      # The six proportions and their sizes
│   │   ├── video_format.dart      # MOV / MP4 / AVI: extension and MIME type
│   │   ├── video_spec.dart        # What to generate (size, seconds, format, seed); 1..60 s, 30 fps, JPEG quality
│   │   ├── psychedelic_motion.dart # How the picture moves, from the seed; loops seamlessly
│   │   ├── timecode.dart          # "mm:ss.ff" and its 5×7 dot font, drawn on the frame
│   │   ├── video_frame_renderer.dart # Frame → half-size render, bilinear scale-up, timecode, JPEG
│   │   ├── video_container.dart   # Packs JPEG frames as Motion JPEG in MOV (QuickTime), MP4 (ISO) or AVI (RIFF)
│   │   ├── generated_video_model.dart # The finished file + where each frame is, file name
│   │   ├── video_estimate.dart    # Time and size estimates; "≈ 3 s", "12,3 MB"
│   │   ├── video_generator_repository.dart # newSpec(), generate() in parallel isolates, repack()
│   │   └── video_download_repository.dart # Saves the file via file_picker's "save as"
│   └── presentation/
│       ├── video_generator_page.dart # Bloc wiring, snack bars; pauses the video when left
│       ├── video_generator_view.dart # Proportion, duration, format, estimate, actions
│       ├── video_player_view.dart # Frame, progress or play/seek controls, caption
│       └── video_frame_image.dart # Decodes and shows one JPEG frame at a time, dropping late ones
└── cron/
    ├── bloc/                      # CronBloc, CronEvent, CronState
    │   ├── cron_bloc.dart
    │   ├── cron_event.dart
    │   └── cron_state.dart
    ├── data/
    │   ├── cron_field.dart        # The 5 fields: ranges, JAN-DEC / SUN-SAT names
    │   ├── cron_macro.dart        # @yearly ... @reboot and what they stand for
    │   ├── cron_schedule.dart     # Parser (with per-field errors) + next runs
    │   ├── cron_description.dart  # Portuguese description ("Às 04:05.")
    │   ├── cron_text.dart         # Portuguese words: lists, weekday plurals (+ shared date names)
    │   ├── cron_model.dart        # Explained expression: description + next runs
    │   ├── cron_example.dart      # The "Exemplos" list
    │   └── cron_repository.dart   # explain(), random(), field positions
    └── presentation/
        ├── cron_page.dart         # Bloc wiring (refreshes the next runs when shown)
        ├── cron_view.dart         # Description, editor + field chips, next runs, reference
        └── cron_examples.dart     # "Exemplos": bottom sheet on phones, dialog on desktop
└── timestamp/
    ├── bloc/                      # TimestampBloc (+ live clock), TimestampEvent, TimestampState
    │   ├── timestamp_bloc.dart
    │   ├── timestamp_event.dart
    │   └── timestamp_state.dart
    ├── data/
    │   ├── local_zone.dart        # The "local" zone: the device's, or a fixed one in tests
    │   ├── timestamp_parser.dart  # Timestamps by digit count; ISO/SQL, BR, long-form, HTTP, JS dates
    │   ├── timestamp_formats.dart # BR, long-form, ISO, SQL, HTTP, relative, ISO week
    │   ├── timestamp_model.dart   # Formats, model, current time, zone choice, examples, errors
    │   └── timestamp_repository.dart # convert(), now(), inputFor() a picked date
    └── presentation/
        ├── timestamp_page.dart    # Bloc wiring; starts/stops the clock with the page
        └── timestamp_view.dart    # Clock, field + calendar, zone choice, examples, formats

assets/
└── icon/                          # Icon sources (generated, see "App icon")
    ├── app_icon.png               # 1024² rounded square — Windows .ico, Linux, fallback
    ├── app_icon_ios.png           # 1024² opaque square — iOS applies its own mask
    ├── app_icon_macos.png         # 1024² canvas, 824² body (Apple's macOS grid)
    ├── app_icon_background.png    # Android adaptive icon — background layer
    ├── app_icon_foreground.png    # Android adaptive icon — foreground layer
    └── app_icon_monochrome.png    # Android 13+ themed icon layer

tool/
├── generate_icon.py               # Draws every icon source; also writes the .ico and Linux icons
├── playstore_publish.sh           # Builds the AAB and publishes it to a Google Play track
├── applestore_publish.sh          # Builds the iOS IPA or macOS .pkg and sends it to TestFlight / App Store review
├── release_notes.txt              # What to Test / What's New per language, loaded by applestore_publish.sh
├── notarize.sh                    # Signs the macOS .app with Developer ID, notarizes it and zips it
├── install_macos.sh               # Builds the macOS release and copies the .app to /Applications
└── store_media/                   # App Store screenshots (see "App Store screenshots")
    ├── capture.py                 # Runs the scenes on a simulator or the Mac and saves the raw captures
    ├── compose.py                 # Frames + captions → assets/store_media/{iphone,ipad,mac} (git-ignored)
    └── creative.py                # Product page header and search result images → assets/store_media/creative/

integration_test/
└── store_media_test.dart          # Scripted scenes for the screenshots, read by capture.py

.github/workflows/
└── release.yml                    # Tag v*.*.* → macOS/Windows/Linux builds on a GitHub Release

linux/packaging/                   # .desktop entry + hicolor icon theme (see its README)

VALIDACAO_130.md                   # Checklist for the 1.3.0 demo video App Review asked for (guideline 2.1)

test/
├── widget_test.dart               # App shell (panel, rail, bottom bar + Mais), every page, export, phone-sized layout
├── shared/                        # Export formats, ListExportRepository, PNG and JPEG encoders; fake_save_dialog.dart + png_decoder.dart helpers
├── uuid/                          # UuidRepository + UuidBloc tests
├── cpf/                           # CpfRepository (check digits, states, batches) + CpfBloc (incl. export) tests
├── cnpj/                          # CnpjRepository (numeric + alphanumeric) + CnpjBloc (incl. export) tests
├── credit_card/                   # CreditCardRepository (Luhn, prefixes, lengths per brand) + CreditCardBloc (incl. export) tests
├── name/                          # Name lists (size, no repeats, particles), NameRepository + NameBloc (incl. export) tests
├── email/                         # EmailRepository (accents, separators, lengths, domains) + EmailBloc (incl. export) tests
├── phone/                         # DDD table, PhoneModel formats, PhoneRepository + PhoneBloc (incl. export) tests
├── license_plate/                 # Series table (contiguous, every state), conversion, LicensePlateRepository + LicensePlateBloc (incl. export) tests
├── validator/                     # ValidatorRepository (every verdict, CSV/JSON input) + ValidatorBloc tests
├── lorem/                         # LoremRepository (unit/amount rules) + LoremBloc tests
├── password/                      # Generation, options, persisted history + PasswordBloc tests
├── cron/                          # Parser + next runs, descriptions, random, CronBloc tests
├── timestamp/                     # Every input format, every output, errors, ISO weeks + TimestampBloc (clock) tests
├── qr_code/                       # Encoding, level limits, samples, PNG output, QrCodeBloc (incl. download) tests
├── image_generator/               # Recipe (deterministic, colorful, resolution-free), previews, ImageGeneratorBloc (incl. download) tests
└── video_generator/               # Motion (seamless loop), timecode, scaling, MOV/MP4/AVI containers, estimates, isolate rendering + cancel, VideoGeneratorBloc (generation, playback, download) tests; video_test_helpers.dart

android/  ios/  linux/  macos/  windows/    # platform runners
```

## App icon

The icon (an ID card with a "just generated" sparkle, on the app's deep-purple
gradient) is drawn programmatically — there is no binary source file to edit.

```powershell
python tool/generate_icon.py     # redraw assets/icon/*, windows .ico, linux icons
dart run flutter_launcher_icons  # propagate to android/, ios/, macos/
```

`tool/generate_icon.py` needs Python 3 with `pillow` and `numpy`. Edit the
constants at the top of that script (colors, tilt) to restyle the icon.

Which tool owns what:

| Platform | Icon location | Written by |
| --- | --- | --- |
| Android | `android/app/src/main/res/{mipmap,drawable}-*/` | `flutter_launcher_icons` |
| iOS | `ios/Runner/Assets.xcassets/AppIcon.appiconset/` | `flutter_launcher_icons` |
| macOS | `macos/Runner/Assets.xcassets/AppIcon.appiconset/` | `flutter_launcher_icons` |
| Windows | `windows/runner/resources/app_icon.ico` | `tool/generate_icon.py` |
| Linux | window icon at runtime + `linux/packaging/icons/` | `tool/generate_icon.py` |

Windows is handled by the script instead of `flutter_launcher_icons` because the
package writes a single 256px frame, while the script embeds 16–256px frames for
a sharp taskbar icon. Linux has no `flutter_launcher_icons` support at all: the
GTK runner loads `assets/icon/app_icon.png` from the bundle at startup
(`linux/runner/my_application.cc`), and packaging uses
[linux/packaging/](linux/packaging/README.md).

The `flutter_launcher_icons` configuration lives in the section of the same name
in [pubspec.yaml](pubspec.yaml).

## Where the app name lives

"Fake Generator" is set per platform; update all of these together:

| Platform | File | Key |
| --- | --- | --- |
| Flutter | `lib/home/presentation/home_page.dart` | `appTitle` (the `AppBar` and `MaterialApp.title` in `lib/main.dart`) |
| Android | `android/app/src/main/AndroidManifest.xml` | `android:label` |
| iOS | `ios/Runner/Info.plist` | `CFBundleDisplayName`, `CFBundleName` |
| macOS | `macos/Runner/Configs/AppInfo.xcconfig` | `PRODUCT_NAME` — it also names the `.app`, so `tool/notarize.sh`, `macos/Runner.xcodeproj/project.pbxproj` and the `Runner.xcscheme` follow it |
| Linux | `linux/runner/my_application.cc`, `linux/packaging/*.desktop` | window title, `Name=` |
| Windows | `windows/runner/main.cpp`, `windows/runner/Runner.rc` | window title, `ProductName` |

The Dart package is `fake_generator`; the application id is
`br.dev.minello.fakegenerator` on every platform (no underscore, since Apple
bundle identifiers do not accept one). It is set in
`android/app/build.gradle.kts` (`namespace` + `applicationId`, plus the
`android/app/src/main/kotlin/br/dev/minello/fakegenerator/` package directory),
`ios/Runner.xcodeproj/project.pbxproj`,
`macos/Runner/Configs/AppInfo.xcconfig`, `linux/CMakeLists.txt`
(`APPLICATION_ID`) and `tool/generate_icon.py` (`LINUX_APP_ID`, which names the
generated hicolor icon files) — and it names the `.desktop` entry and the
icons under `linux/packaging/`, so those files must be renamed alongside it.

## Commands

```powershell
flutter pub get             # install/sync dependencies
flutter run -d windows      # run on Windows desktop with hot reload
flutter analyze             # static analysis / lint
flutter test                # run all tests
dart format .               # format code

flutter build windows       # release build per platform
flutter build macos
flutter build linux
flutter build apk
flutter build ipa
```

Desktop builds keep a CMake cache under `build/`. After renaming the binary or
changing CMake settings, run `flutter clean` first, and close any running copy of
the app — a running instance locks `flutter_windows.dll` and the build fails on
the install step with `Permission denied`.

## App Store screenshots

The screenshots are produced by code, like the icon. A scripted integration
test ([integration_test/store_media_test.dart](integration_test/store_media_test.dart))
opens each feature and fills it in; [tool/store_media/capture.py](tool/store_media/capture.py)
runs it and grabs a screenshot at every `@@SHOT` marker the test prints;
[tool/store_media/compose.py](tool/store_media/compose.py) puts each capture in
a device frame (or a macOS window) over the icon's violet, under a caption.

```bash
xcrun simctl list devices available            # pick the simulators' UDIDs
xcrun simctl boot <udid>
python3 tool/store_media/capture.py <iphone udid> iphone   # e.g. iPhone 18 Pro Max
python3 tool/store_media/capture.py <ipad udid> ipad       # iPad Pro 13-inch: the handle box in compose.py assumes 2064×2752
python3 tool/store_media/capture.py mac                    # draws a 1040×680 @2x window off screen
python3 tool/store_media/compose.py                        # every device captured
```

`compose.py` needs Python 3 with `pillow` (a throwaway venv is enough:
`python3 -m venv /tmp/sm && /tmp/sm/bin/pip install pillow`, then run it with
`/tmp/sm/bin/python`); it uses the system's SF Pro, so it runs on macOS. The
raw captures go to `build/store_media/<device>/` and the final PNGs to
`assets/store_media/` — `iphone/` (1284 × 2778), `ipad/` (2064 × 2752) and
`mac/` (2880 × 1800, the app in a window over the icon's violet) — which
`.gitignore` leaves out and `pubspec.yaml` does not bundle, so upload them to
App Store Connect from there. There are 10 scenes, the most the App Store
shows: six for the documents (CPF list, state picker, alphanumeric CNPJ,
export menu, validator, pasted JSON), then cron, UUID, Lorem Ipsum and QR
Code. Captions are in `SCREENSHOTS` in `compose.py`; scenes
in the `screenshots` test. `capture.py` also accepts a comma-separated list of
scenes as its last argument.

### Header and search result images

Since iOS 27 the App Store also shows a product page header and a search
result image ("Cabeçalho e resultados de busca" in App Store Connect).
[tool/store_media/creative.py](tool/store_media/creative.py) draws them in
`assets/store_media/creative/`, with the same `pillow` setup:

| File | Size | Use |
| --- | --- | --- |
| `universal_5244x2950.png` | 16:9, PNG | one image for both placements |
| `header_3840x1646.png` | 21:9 | product page header |
| `search_3840x2560.png` | 3:2 | search result; needs the iPhone captures |

The App Store crops them per device, so everything that must be seen — the
phrase "Pronto para o novo CNPJ" and a card with the Receita Federal's
alphanumeric example — sits inside the safe area of Apple's templates
(`UNIVERSAL`, `HEADER`, `SEARCH` in the script); the floating CPFs and CNPJs
around it may be cut. The search image adds the validator on an iPhone. They
have no alpha channel, which the App Store rejects. Check the crops with the
preview in App Store Connect before saving.

## Releases

[.github/workflows/release.yml](.github/workflows/release.yml) builds the desktop
apps and attaches them to a GitHub Release. Trigger it by pushing a tag, or
from *Actions → Release → Run workflow* with a version (the workflow then
creates the tag on the commit it built):

```bash
git tag v1.2.0 && git push origin v1.2.0
```

The version (`X.Y.Z`) becomes the `--build-name` of every build. The release
gets `FakeGenerator-macos.zip`, `FakeGenerator-windows.zip` and
`FakeGenerator-linux.zip`, with notes generated from the commits.

The repository is private, so those release assets only open for people with
access to it. The public downloads come from a Cloudflare R2 bucket instead:
the workflow uploads the three zips to

```
<R2_PUBLIC_URL>/releases/v<version>/FakeGenerator-{macos,windows,linux}.zip
<R2_PUBLIC_URL>/releases/latest/FakeGenerator-{macos,windows,linux}.zip
<R2_PUBLIC_URL>/releases/latest.json   # {version, published_at, downloads: {macos, windows, linux}}
```

`latest/` and `latest.json` only move forward: releasing an older patch (1.4.1
after 1.5.0) uploads its versioned folder but leaves `latest` alone. Versioned
files are cached as immutable, `latest` for 5 minutes. The links appear in the
run summary and at the top of the GitHub Release notes; the landing page can
point at `latest/` (fixed URLs) or read `latest.json`.

The bucket (`fake-generator-downloads`), its public domain
(`https://downloads.minello.dev.br`, the `R2_PUBLIC_URL`) and the CORS rule
that lets the landing page read `latest.json` are managed by Terraform in the
site's `infra/` stack (`fake_generator_downloads.tf`). The only manual step is
the upload token:

1. On the R2 page itself (R2 → Overview → *API Tokens → Manage*, not the
   account-wide *Manage Account → API Tokens*), *Create Account API token*
   with *Object Read & Write*, applied to that bucket only. It shows the access
   key ID and secret access key once; the account ID is on the R2 overview
   page.

The macOS zip is signed with Developer ID and notarized, so it opens without a
Gatekeeper warning. A local `flutter build macos` is only good on the machine
that built it. To do the same locally:

```bash
flutter build macos --release
tool/notarize.sh   # signs with Developer ID, notarizes, writes build/macos/FakeGenerator-macos.zip
```

It uses the same `ASC_ISSUER_ID`, `ASC_KEY_ID` and `TEAM_ID` as
`tool/applestore_publish.sh`, and needs the *Developer ID Application*
certificate in the keychain (Xcode → Settings → Accounts → Manage Certificates
→ +).

The Release configuration signs with the team's *Apple Development* certificate
(which `applestore_publish.sh` relies on), and the CI runner does not have it.
The workflow therefore builds with an `XCODE_XCCONFIG_FILE` override that makes
the build ad-hoc signed; `notarize.sh` then re-signs it with Developer ID.

The workflow reads these repository variables (*Settings → Secrets and
variables → Actions → Variables*):

| Variable | Content |
| --- | --- |
| `R2_BUCKET` | Name of the R2 bucket |
| `R2_PUBLIC_URL` | Public URL of the bucket, e.g. `https://downloads.minello.dev.br` |

and these repository secrets (the `version` job fails right away if any R2
setting is missing, before the builds start):

| Secret | Content |
| --- | --- |
| `R2_ACCOUNT_ID` | Cloudflare account ID |
| `R2_ACCESS_KEY_ID` | Access key ID of the R2 API token |
| `R2_SECRET_ACCESS_KEY` | Secret access key of the R2 API token |
| `MACOS_CERTIFICATE_P12` | Developer ID Application certificate + private key, exported as `.p12`, in base64 |
| `MACOS_CERTIFICATE_PASSWORD` | Password of that `.p12` |
| `ASC_KEY_P8` | Contents of the App Store Connect API key (`AuthKey_<ID>.p8`) |
| `ASC_KEY_ID` | ID of that key |
| `ASC_ISSUER_ID` | Issuer ID (App Store Connect → Users and Access → Integrations) |

## Dependencies

- `flutter_bloc` — state management (BLoC).
- `cupertino_icons` — icons.
- `shared_preferences` — keeps the recent passwords across restarts.
- `qr` — QR Code encoding (pure Dart).
- `file_picker` — the "save as" dialog used to download QR Codes and images as PNG and to export CPF/CNPJ lists.
- `bloc_test` (dev) — Bloc unit testing.
- `shared_preferences_platform_interface` (dev) — in-memory preferences for
  tests (`InMemorySharedPreferencesAsync`), since the plugin is not registered
  there.
- `file_picker_platform_interface` (dev) — lets the widget tests replace the
  native save dialog with a fake.
- `flutter_launcher_icons` (dev) — generates the native launcher icons.
- `integration_test` (dev, SDK) — runs the App Store screenshot scenes on a
  simulator or the Mac.

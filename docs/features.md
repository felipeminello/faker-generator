# Features

What every tool does, option by option. For a quick overview, see the
[README](../README.md).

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
  (a-z)**, **Números (0-9)** and **Caracteres especiais**, all on by default,
  and pick which special characters to use: all 32 ASCII punctuation characters
  are offered and none starts selected, so passwords have only letters and
  digits until you choose some (**Limpar seleção** deselects them all). Every
  enabled class with characters to use contributes at least one. Changing an
  option regenerates the password on the spot; **Gerar nova** makes another one.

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

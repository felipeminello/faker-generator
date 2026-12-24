# Architecture

The app follows the **BLoC pattern** (see [CLAUDE.md](../CLAUDE.md)). Each feature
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
└── icon/                          # Icon sources (generated, see branding.md)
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
├── notarize.sh                    # Signs the macOS .app with Developer ID, notarizes it and zips it
├── install_macos.sh               # Builds the macOS release and copies the .app to /Applications
└── store_media/                   # App Store screenshots (see store-screenshots.md)
    ├── capture.py                 # Runs the scenes on a simulator or the Mac and saves the raw captures
    ├── compose.py                 # Frames + captions → assets/store_media/{iphone,ipad,mac} (git-ignored)
    └── creative.py                # Product page header and search result images → assets/store_media/creative/

integration_test/
└── store_media_test.dart          # Scripted scenes for the screenshots, read by capture.py

.github/
├── workflows/
│   ├── ci.yml                     # Format, analyze and test on every pull request and push to main
│   └── release.yml                # Tag v*.*.* → macOS/Windows/Linux builds on a GitHub Release
├── ISSUE_TEMPLATE/                # Bug report and feature request forms
├── PULL_REQUEST_TEMPLATE.md
└── dependabot.yml                 # Monthly updates of pub packages and actions

docs/
├── features.md                    # Every tool and option
├── architecture.md                # This file
├── branding.md                    # Icon, app name and application id
├── releasing.md                   # Release workflow, signing, downloads
└── store-screenshots.md           # Store screenshots made by code

README.md  README.pt-BR.md         # Overview, download, run from source (keep both in sync)
CONTRIBUTING.md                    # Setup, checks and conventions for contributors
CODE_OF_CONDUCT.md  SECURITY.md  LICENSE
CLAUDE.md                          # Design decisions of each tool, also read by coding assistants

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

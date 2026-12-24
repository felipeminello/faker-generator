<p align="center">
  <img src="assets/icon/app_icon.png" alt="" width="112" height="112">
</p>

<h1 align="center">Fake Generator</h1>

<p align="center">
  Test data for Brazilian developers and QA — offline, one click to copy.<br>
  <a href="https://fake-generator.minello.dev.br">Website and live demo</a> ·
  <a href="#download">Download</a> ·
  <a href="README.pt-BR.md">Leia em português</a>
</p>

<p align="center">
  <a href="https://github.com/felipeminello/faker-generator/actions/workflows/ci.yml"><img src="https://github.com/felipeminello/faker-generator/actions/workflows/ci.yml/badge.svg" alt="CI status"></a>
  <a href="https://github.com/felipeminello/faker-generator/releases/latest"><img src="https://img.shields.io/github/v/release/felipeminello/faker-generator" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT license"></a>
</p>

Fake Generator is an open source Flutter app for **Windows, macOS, Linux,
Android and iOS** that generates and validates **CPF** and **CNPJ** numbers —
including the new **alphanumeric CNPJ** — and gathers the other small tools you
reach for when filling in forms, fixtures and test environments. Everything
runs on the device: the app makes no network calls. Its interface is in
Brazilian Portuguese.

## Tools

| Section | Tools |
| --- | --- |
| **CPF e CNPJ** | CPF and CNPJ generators (numeric and alphanumeric), and a validator that explains what is wrong with a number |
| **Desenvolvimento** | UUID v4, cron expressions explained in Portuguese, Unix timestamp converter |
| **Dados cadastrais** | Names, emails, phone numbers, passwords, credit card numbers, vehicle plates (Mercosul and old format) |
| **Texto e mídia** | Lorem Ipsum, QR Codes, test images (PNG) and test videos (MOV, MP4, AVI) |

CPFs, CNPJs, names, emails, phones, cards and plates come one at a time or in
lists of up to 1000, exportable as **CSV**, **JSON** or **TXT**. Every option is
described in [docs/features.md](docs/features.md).

> [!IMPORTANT]
> The data is for testing software only. Values are drawn at random, not looked
> up, so one may coincide with a real document, phone or plate. Do not use them
> to impersonate anyone, and do not call or message generated contacts.

## Download

Always the latest version, as a zip — extract it and open the app:

- [macOS](https://downloads.minello.dev.br/releases/latest/FakeGenerator-macos.zip) (signed and notarized)
- [Windows](https://downloads.minello.dev.br/releases/latest/FakeGenerator-windows.zip) (not signed yet: SmartScreen may warn the first time)
- [Linux](https://downloads.minello.dev.br/releases/latest/FakeGenerator-linux.zip) (x64, GTK 3)

What changed in each version is on the
[releases page](https://github.com/felipeminello/faker-generator/releases).
Android and iOS have no published build: run them from source.

## Run from source

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install)
(stable channel, Dart 3.12.1 or later) and the toolchain of the platform you
are targeting (`flutter doctor` tells what is missing).

```bash
git clone https://github.com/felipeminello/faker-generator.git
cd faker-generator
flutter pub get
flutter run -d macos     # or windows, linux, or a device id from `flutter devices`
```

## Contributing

Bug reports, ideas and pull requests are welcome, in Portuguese or English.
[CONTRIBUTING.md](CONTRIBUTING.md) covers the setup, the checks CI runs and the
architecture new code should follow. By taking part you agree to the
[Code of Conduct](CODE_OF_CONDUCT.md). Please report vulnerabilities privately,
as described in [SECURITY.md](SECURITY.md).

## Documentation

| Document | About |
| --- | --- |
| [docs/features.md](docs/features.md) | Every tool and option, formats, limits and layouts |
| [docs/architecture.md](docs/architecture.md) | BLoC layers, project structure, dependencies |
| [docs/branding.md](docs/branding.md) | How the icon is drawn; where the app name and id are set |
| [docs/releasing.md](docs/releasing.md) | Release workflow, signing and downloads (maintainers) |
| [docs/store-screenshots.md](docs/store-screenshots.md) | Store screenshots made by code (maintainers) |

## License

[MIT](LICENSE) © 2026 Felipe Minello

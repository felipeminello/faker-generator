<p align="center">
  <img src="assets/icon/app_icon.png" alt="" width="112" height="112">
</p>

<h1 align="center">Fake Generator</h1>

<p align="center">
  Dados de teste para quem desenvolve e testa software no Brasil — offline, com um clique para copiar.<br>
  <a href="https://fake-generator.minello.dev.br">Site e demonstração</a> ·
  <a href="#download">Download</a> ·
  <a href="README.md">Read in English</a>
</p>

O Fake Generator é um app em Flutter, de código aberto, para **Windows, macOS,
Linux, Android e iOS**. Ele gera e valida **CPF** e **CNPJ** — inclusive o novo
**CNPJ alfanumérico** — e reúne as outras ferramentas pequenas que fazem falta
na hora de preencher formulários, fixtures e ambientes de teste. Tudo roda no
dispositivo: o app não faz chamadas de rede.

## Ferramentas

| Seção | Ferramentas |
| --- | --- |
| **CPF e CNPJ** | Geradores de CPF e CNPJ (numérico e alfanumérico) e um validador que explica o que está errado em cada número |
| **Desenvolvimento** | UUID v4, expressões cron explicadas em português, conversor de timestamp Unix |
| **Dados cadastrais** | Nomes, e-mails, telefones, senhas, cartões de crédito e placas de veículos (Mercosul e antiga) |
| **Texto e mídia** | Lorem Ipsum, QR Codes, imagens (PNG) e vídeos de teste (MOV, MP4, AVI) |

CPFs, CNPJs, nomes, e-mails, telefones, cartões e placas saem um a um ou em
listas de até 1000, exportáveis em **CSV**, **JSON** ou **TXT**. Todas as opções
estão em [docs/features.md](docs/features.md) (em inglês).

> [!IMPORTANT]
> Os dados servem só para testar software. Os valores são sorteados, não
> consultados, então podem coincidir com um documento, telefone ou placa de
> verdade. Não os use para se passar por ninguém nem para ligar ou mandar
> mensagem.

## Download

Sempre a versão mais recente, em zip — descompacte e abra o app:

- [macOS](https://downloads.minello.dev.br/releases/latest/FakeGenerator-macos.zip) (assinado e notarizado)
- [Windows](https://downloads.minello.dev.br/releases/latest/FakeGenerator-windows.zip) (ainda não assinado: o SmartScreen pode avisar na primeira vez)
- [Linux](https://downloads.minello.dev.br/releases/latest/FakeGenerator-linux.zip) (x64, GTK 3)

O que mudou em cada versão está na
[página de releases](https://github.com/felipeminello/faker-generator/releases).
Android e iOS não têm build publicado: rode a partir do código.

## Rodando a partir do código

Você precisa do [Flutter](https://docs.flutter.dev/get-started/install) (canal
stable, Dart 3.12.1 ou mais novo) e das ferramentas da plataforma de destino (o
`flutter doctor` diz o que falta).

```bash
git clone https://github.com/felipeminello/faker-generator.git
cd faker-generator
flutter pub get
flutter run -d macos     # ou windows, linux, ou o id de um aparelho do `flutter devices`
```

## Contribuindo

Relatos de bug, ideias e pull requests são bem-vindos. O
[CONTRIBUTING.md](CONTRIBUTING.md) explica o ambiente, as verificações do CI e a
arquitetura que o código novo deve seguir. Ao participar, você concorda com o
[Código de Conduta](CODE_OF_CONDUCT.md). Vulnerabilidades devem ser relatadas em
particular, como descrito em [SECURITY.md](SECURITY.md).

## Licença

[MIT](LICENSE) © 2026 Felipe Minello

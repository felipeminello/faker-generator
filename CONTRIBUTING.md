# Contribuindo com o Fake Generator

Obrigado pelo interesse! Issues e pull requests podem ser em português ou em
inglês (*issues and pull requests in English are welcome too*).

## Antes de começar

- **Bug:** procure nas [issues](https://github.com/felipeminello/faker-generator/issues)
  se já foi relatado. Se não, abra uma com o formulário de bug.
- **Ferramenta nova ou mudança grande:** abra uma issue de sugestão antes de
  escrever código, para combinarmos o escopo. O foco do app são dados de teste
  para o Brasil e utilitários de desenvolvimento.
- **Correção pequena:** pode mandar o pull request direto.
- **Vulnerabilidade:** não abra uma issue; siga o [SECURITY.md](SECURITY.md).

Nunca coloque dados de pessoas ou empresas reais em issues, testes ou exemplos.
Use valores gerados pelo próprio app.

## Ambiente

Você precisa do Flutter no canal stable, com Dart 3.12.1 ou mais novo. A versão
exata usada no CI está em `FLUTTER_VERSION`, em
[.github/workflows/ci.yml](.github/workflows/ci.yml).

```bash
flutter pub get
flutter run -d macos     # ou windows, linux, ou o id de um aparelho
```

Não é preciso nenhuma credencial para rodar, testar ou compilar em modo debug.
O `.envrc` e os scripts de publicação em `tool/` são só para quem mantém o
projeto. Dois casos em que a assinatura da Apple aparece:

- **`flutter build macos --release`** usa o certificado do time do projeto. Para
  compilar sem ele, use a mesma saída do passo "Build app bundle (ad-hoc
  signed)" de [release.yml](.github/workflows/release.yml), com
  `XCODE_XCCONFIG_FILE`.
- **iPhone ou iPad físico** pede um time seu: troque-o no Xcode, mas não inclua
  essa mudança no pull request. No simulador não precisa.

No desktop, depois de mexer no CMake ou no nome do binário, rode
`flutter clean`. No Windows, feche o app antes de compilar: aberto, ele trava a
`flutter_windows.dll` e o build falha com `Permission denied`.

## Arquitetura

O app segue o padrão **BLoC**, com uma pasta por ferramenta em `lib/`:
`presentation/` (widgets) → `bloc/` (eventos e estados) → `data/` (regras e
repositórios). Widgets só disparam eventos e desenham o estado; nunca chamam um
repositório. Veja [docs/architecture.md](docs/architecture.md) e, para as
decisões de cada ferramenta, o [CLAUDE.md](CLAUDE.md), que serve de guia tanto
para pessoas quanto para assistentes de código.

Ao criar uma ferramenta:

- adicione-a em `_sections`, em `lib/home/presentation/home_page.dart`;
- ofereça os dois layouts, coluna única e `TwoPaneLayout`;
- reaproveite `ListGeneratorView` e `ListExportRepository` se ela gera listas;
- teste o repositório e o bloc, e a página em `test/widget_test.dart`;
- descreva-a em [docs/features.md](docs/features.md) e inclua os arquivos em
  [docs/architecture.md](docs/architecture.md).

Os textos da interface são em português do Brasil. Evite dependências novas
quando o código em Dart puro for razoável; se precisar de uma, use
`flutter pub add` e explique o motivo no pull request.

## Verificações

O CI roda estes três comandos em cada pull request. Rode-os antes de enviar:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Os testes não podem depender do fuso horário, do idioma nem da rede da máquina.

## Pull requests

1. Faça um fork e crie um branch a partir da `main`.
2. Mantenha cada pull request com um assunto só, com testes para o que mudou.
3. Escreva os commits no estilo
   [Conventional Commits](https://www.conventionalcommits.org/pt-br/), como
   `feat: gerar inscrição estadual` ou `fix: corrigir DDD do Acre`.
4. Preencha o modelo do pull request. Se a interface mudou, inclua imagens.

Não envie arquivos grandes nem binários (vídeos, instaladores, datasets). Os
ícones são gerados por script: veja [docs/branding.md](docs/branding.md).

Ao contribuir, você concorda em licenciar sua contribuição sob a
[licença MIT](LICENSE) do projeto e em seguir o
[Código de Conduta](CODE_OF_CONDUCT.md).

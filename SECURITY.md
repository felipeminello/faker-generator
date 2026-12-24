# Política de segurança

*English: please report vulnerabilities privately through
[GitHub's security advisories](https://github.com/felipeminello/faker-generator/security/advisories/new),
not in a public issue.*

## Versões com suporte

Só a [versão mais recente](https://github.com/felipeminello/faker-generator/releases/latest)
recebe correções de segurança.

## Como relatar uma vulnerabilidade

Não abra uma issue pública. Use o
[relato privado do GitHub](https://github.com/felipeminello/faker-generator/security/advisories/new)
(aba *Security* → *Report a vulnerability*) e inclua:

- a versão do app e o sistema operacional;
- os passos para reproduzir;
- o impacto que você enxerga.

O projeto é mantido por uma pessoa, no tempo livre. Você recebe uma resposta
assim que possível, e o crédito pela descoberta na publicação da correção, se
quiser.

## O que interessa

O app funciona offline e não tem servidor, conta nem telemetria. São exemplos
relevantes:

- senhas geradas de forma previsível, ou o histórico de senhas acessível a
  outros aplicativos;
- arquivos gravados fora do lugar escolhido na janela de salvar;
- texto colado ou digitado que trave o app ou execute algo inesperado;
- problemas nos workflows de build e release, ou nos arquivos de download.

Dois comportamentos são conhecidos e intencionais: as 10 últimas senhas ficam em
texto puro no armazenamento local do app, e um valor sorteado pode coincidir com
um documento, telefone ou placa de verdade.

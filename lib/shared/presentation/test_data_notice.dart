import 'package:flutter/material.dart';

/// Notice shown on the list generators (CPF, CNPJ, card numbers, plates,
/// names) saying what the values are for and what they are not.
///
/// It stays on screen, rather than in a one-time dialog, because App Review
/// rejected the app under guideline 5 (legal) for generating Brazilian
/// taxpayer numbers: whoever opens the page has to see that they are
/// fictitious test data that must not be used as someone's document.
class TestDataNotice extends StatelessWidget {
  const TestDataNotice({super.key, this.text = documentsText});

  /// The notice of the CPF and CNPJ pages.
  static const documentsText =
      'Só para testar software. Os números são sorteados pelo algoritmo '
      'público dos dígitos verificadores: não são documentos, não saem de '
      'nenhum cadastro da Receita Federal e não devem ser usados para '
      'identificar você ou outra pessoa em cadastros reais. Usar documento '
      'de terceiros ou falso é crime.';

  /// The notice of the card number page.
  static const cardsText =
      'Só para testar software. Os números seguem o prefixo da bandeira e '
      'o algoritmo de Luhn, mas não pertencem a nenhum cartão emitido: não '
      'têm titular, conta nem limite, e qualquer compra real com eles é '
      'recusada. Usar cartão de terceiros ou falso é crime.';

  /// The notice of the vehicle plate page.
  static const platesText =
      'Só para testar software. As placas são sorteadas nas séries de '
      'letras de cada estado, sem consulta a nenhum cadastro (Renavam ou '
      'Detran): podem coincidir com a de um veículo real, mas não dizem '
      'nada sobre ele nem sobre o dono. Usar placa falsa ou adulterada é '
      'crime.';

  /// The notice of the name page.
  static const namesText =
      'Só para testar software. Os nomes são combinações sorteadas de '
      'prenomes e sobrenomes comuns no Brasil, sem consulta a nenhum '
      'cadastro: podem coincidir com o de uma pessoa real, mas não a '
      'identificam. Não os use para se passar por outra pessoa.';

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.science_outlined,
              size: 20,
              color: theme.colorScheme.onSecondaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

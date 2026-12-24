import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/presentation/export_button.dart';
import '../../shared/presentation/list_generator_view.dart';
import '../../shared/presentation/test_data_notice.dart';
import '../bloc/credit_card_bloc.dart';
import 'credit_card_options.dart';

/// Presentation page for the card number generator feature.
class CreditCardPage extends StatelessWidget {
  const CreditCardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreditCardBloc, CreditCardState>(
      listenWhen: (previous, current) => previous.export != current.export,
      listener: (context, state) =>
          showExportResult(context, state.export, state.savedTo),
      child: BlocBuilder<CreditCardBloc, CreditCardState>(
        builder: (context, state) {
          final bloc = context.read<CreditCardBloc>();

          return ListGeneratorView(
            title: 'Cartão de crédito',
            description:
                'Números de cartão fictícios, com o prefixo e o tamanho da '
                'bandeira escolhida e dígito verificador que passa na '
                'validação de Luhn. Gere um ou uma lista sem repetições para '
                'testar formulários de pagamento.',
            icon: Icons.credit_card,
            notice: TestDataNotice.cardsText,
            options: CreditCardOptions(
              count: state.count,
              brand: state.brand,
              masked: state.masked,
              onCountChanged: (count) =>
                  bloc.add(CreditCardCountChanged(count)),
              onBrandChanged: (brand) =>
                  bloc.add(CreditCardBrandChanged(brand)),
              onMaskToggled: (masked) =>
                  bloc.add(CreditCardMaskToggled(masked)),
            ),
            values: state.values,
            regenerateLabel: state.count == 1 ? 'Gerar novo' : 'Gerar novos',
            onGenerate: () => bloc.add(const CreditCardRequested()),
            onClear: () => bloc.add(const CreditCardCleared()),
            onExport: state.canExport
                ? (format) => bloc.add(CreditCardExportRequested(format))
                : null,
          );
        },
      ),
    );
  }
}

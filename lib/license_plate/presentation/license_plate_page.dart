import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/presentation/export_button.dart';
import '../../shared/presentation/list_generator_view.dart';
import '../../shared/presentation/test_data_notice.dart';
import '../bloc/license_plate_bloc.dart';
import 'license_plate_options.dart';

/// Presentation page for the vehicle plate generator feature.
class LicensePlatePage extends StatelessWidget {
  const LicensePlatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<LicensePlateBloc, LicensePlateState>(
      listenWhen: (previous, current) => previous.export != current.export,
      listener: (context, state) =>
          showExportResult(context, state.export, state.savedTo),
      child: BlocBuilder<LicensePlateBloc, LicensePlateState>(
        builder: (context, state) {
          final bloc = context.read<LicensePlateBloc>();

          return ListGeneratorView(
            title: 'Placa de veículo',
            description:
                'Placas brasileiras no padrão Mercosul ou no antigo, com as '
                'letras das séries de cada estado. Gere uma ou uma lista sem '
                'repetições para testar cadastros de veículos; trocar o '
                'formato converte as placas da tela.',
            icon: Icons.directions_car,
            notice: TestDataNotice.platesText,
            options: LicensePlateOptions(
              count: state.count,
              uf: state.uf,
              format: state.format,
              hyphen: state.hyphen,
              onCountChanged: (count) =>
                  bloc.add(LicensePlateCountChanged(count)),
              onUfChanged: (uf) => bloc.add(LicensePlateUfChanged(uf)),
              onFormatChanged: (format) =>
                  bloc.add(LicensePlateFormatChanged(format)),
              onHyphenToggled: (hyphen) =>
                  bloc.add(LicensePlateHyphenToggled(hyphen)),
            ),
            values: state.values,
            regenerateLabel: state.count == 1 ? 'Gerar nova' : 'Gerar novas',
            onGenerate: () => bloc.add(const LicensePlateRequested()),
            onClear: () => bloc.add(const LicensePlateCleared()),
            onExport: state.canExport
                ? (format) => bloc.add(LicensePlateExportRequested(format))
                : null,
          );
        },
      ),
    );
  }
}

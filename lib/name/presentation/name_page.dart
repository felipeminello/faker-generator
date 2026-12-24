import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/presentation/export_button.dart';
import '../../shared/presentation/list_generator_view.dart';
import '../../shared/presentation/test_data_notice.dart';
import '../bloc/name_bloc.dart';
import 'name_options.dart';

/// Presentation page for the person name generator feature.
class NamePage extends StatelessWidget {
  const NamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<NameBloc, NameState>(
      listenWhen: (previous, current) => previous.export != current.export,
      listener: (context, state) =>
          showExportResult(context, state.export, state.savedTo),
      child: BlocBuilder<NameBloc, NameState>(
        builder: (context, state) {
          final bloc = context.read<NameBloc>();

          return ListGeneratorView(
            title: 'Nome',
            description:
                'Nomes completos brasileiros, masculinos ou femininos: '
                'prenome (simples ou composto) e um ou dois sobrenomes. Gere '
                'um ou uma lista sem repetições para preencher cadastros de '
                'teste; toque num nome da lista para copiá-lo.',
            icon: Icons.person,
            notice: TestDataNotice.namesText,
            options: NameOptions(
              count: state.count,
              gender: state.gender,
              onCountChanged: (count) => bloc.add(NameCountChanged(count)),
              onGenderChanged: (gender) => bloc.add(NameGenderChanged(gender)),
            ),
            values: state.values,
            regenerateLabel: state.count == 1 ? 'Gerar novo' : 'Gerar novos',
            onGenerate: () => bloc.add(const NameRequested()),
            onClear: () => bloc.add(const NameCleared()),
            onExport: state.canExport
                ? (format) => bloc.add(NameExportRequested(format))
                : null,
          );
        },
      ),
    );
  }
}

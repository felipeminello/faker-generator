import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/presentation/export_button.dart';
import '../../shared/presentation/list_generator_view.dart';
import '../../shared/presentation/test_data_notice.dart';
import '../bloc/phone_bloc.dart';
import 'phone_options.dart';

/// Presentation page for the phone number generator feature.
class PhonePage extends StatelessWidget {
  const PhonePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<PhoneBloc, PhoneState>(
      listenWhen: (previous, current) => previous.export != current.export,
      listener: (context, state) =>
          showExportResult(context, state.export, state.savedTo),
      child: BlocBuilder<PhoneBloc, PhoneState>(
        builder: (context, state) {
          final bloc = context.read<PhoneBloc>();

          return ListGeneratorView(
            title: 'Telefone',
            description:
                'Celulares e fixos brasileiros com os DDDs de cada estado. '
                'Gere um ou uma lista sem repetições para testar cadastros e '
                'máscaras; trocar o formato reescreve os números da tela.',
            icon: Icons.phone,
            notice: TestDataNotice.phonesText,
            options: PhoneOptions(
              count: state.count,
              kind: state.kind,
              uf: state.uf,
              format: state.format,
              onCountChanged: (count) => bloc.add(PhoneCountChanged(count)),
              onKindChanged: (kind) => bloc.add(PhoneKindChanged(kind)),
              onUfChanged: (uf) => bloc.add(PhoneUfChanged(uf)),
              onFormatChanged: (format) => bloc.add(PhoneFormatChanged(format)),
            ),
            values: state.values,
            regenerateLabel: state.count == 1 ? 'Gerar novo' : 'Gerar novos',
            onGenerate: () => bloc.add(const PhoneRequested()),
            onClear: () => bloc.add(const PhoneCleared()),
            onExport: state.canExport
                ? (format) => bloc.add(PhoneExportRequested(format))
                : null,
          );
        },
      ),
    );
  }
}

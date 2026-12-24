import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/presentation/export_button.dart';
import '../../shared/presentation/list_generator_view.dart';
import '../../shared/presentation/test_data_notice.dart';
import '../bloc/email_bloc.dart';
import 'email_options.dart';

/// Presentation page for the email address generator feature.
class EmailPage extends StatelessWidget {
  const EmailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<EmailBloc, EmailState>(
      listenWhen: (previous, current) => previous.export != current.export,
      listener: (context, state) =>
          showExportResult(context, state.export, state.savedTo),
      child: BlocBuilder<EmailBloc, EmailState>(
        builder: (context, state) {
          final bloc = context.read<EmailBloc>();

          return ListGeneratorView(
            title: 'E-mail',
            description:
                'Endereços de e-mail com nomes brasileiros, em domínios '
                'reservados para testes ou de provedores conhecidos. Gere um '
                'ou uma lista sem repetições para preencher cadastros; toque '
                'num endereço da lista para copiá-lo.',
            icon: Icons.email,
            notice: TestDataNotice.emailsText,
            options: EmailOptions(
              count: state.count,
              domain: state.domain,
              onCountChanged: (count) => bloc.add(EmailCountChanged(count)),
              onDomainChanged: (domain) => bloc.add(EmailDomainChanged(domain)),
            ),
            values: state.values,
            regenerateLabel: state.count == 1 ? 'Gerar novo' : 'Gerar novos',
            onGenerate: () => bloc.add(const EmailRequested()),
            onClear: () => bloc.add(const EmailCleared()),
            onExport: state.canExport
                ? (format) => bloc.add(EmailExportRequested(format))
                : null,
          );
        },
      ),
    );
  }
}

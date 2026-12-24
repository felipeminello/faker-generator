import 'package:bloc_test/bloc_test.dart';
import 'package:fake_generator/email/bloc/email_bloc.dart';
import 'package:fake_generator/email/data/email_domain.dart';
import 'package:fake_generator/email/data/email_model.dart';
import 'package:fake_generator/email/data/email_repository.dart';
import 'package:fake_generator/shared/data/export_format.dart';
import 'package:fake_generator/shared/data/list_export_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../shared/fake_save_dialog.dart';

const _joao = EmailModel('joao.silva', 'example.com');
const _maria = EmailModel('mcosta87', 'example.org');
const _real = EmailModel('ana.souza1990', 'gmail.com');

/// Hands out [_joao], [_maria], [_joao]... at the reserved domains, [_real]
/// at the providers, and records each request.
class _FakeEmailRepository implements EmailRepository {
  final requests = <(int, EmailDomain)>[];

  @override
  EmailModel generate(EmailDomain domain) => _joao;

  @override
  List<EmailModel> generateMany(int count, EmailDomain domain) {
    requests.add((count, domain));
    return [
      for (var i = 0; i < count; i++)
        domain == EmailDomain.providers
            ? _real
            : i.isEven
            ? _joao
            : _maria,
    ];
  }
}

void main() {
  late _FakeEmailRepository repository;
  late FakeSaveDialog dialog;

  setUp(() {
    repository = _FakeEmailRepository();
    dialog = FakeSaveDialog(Uri.file('/tmp/emails-teste.csv'));
  });

  EmailBloc build() =>
      EmailBloc(repository, ListExportRepository(saveFile: dialog.call));

  group('EmailBloc', () {
    test('starts empty, one address at a reserved domain at a time', () {
      final state = build().state;
      expect(state, const EmailState());
      expect(state.count, 1);
      expect(state.domain, EmailDomain.reserved);
      expect(state.values, isEmpty);
    });

    blocTest<EmailBloc, EmailState>(
      'generates as many addresses as the amount asks for',
      build: build,
      act: (bloc) => bloc
        ..add(const EmailCountChanged(3))
        ..add(const EmailRequested()),
      expect: () => const [
        EmailState(count: 3),
        EmailState(count: 3, emails: [_joao, _maria, _joao]),
      ],
      verify: (bloc) {
        expect(repository.requests, [(3, EmailDomain.reserved)]);
        expect(bloc.state.values, [
          'joao.silva@example.com',
          'mcosta87@example.org',
          'joao.silva@example.com',
        ]);
      },
    );

    blocTest<EmailBloc, EmailState>(
      'regenerates the addresses on screen when the amount or the domain '
      'changes',
      build: build,
      act: (bloc) => bloc
        ..add(const EmailRequested())
        ..add(const EmailCountChanged(2))
        ..add(const EmailDomainChanged(EmailDomain.providers))
        ..add(const EmailDomainChanged(EmailDomain.providers))
        ..add(const EmailDomainChanged(EmailDomain.reserved)),
      expect: () => const [
        EmailState(emails: [_joao]),
        EmailState(count: 2, emails: [_joao, _maria]),
        EmailState(
          count: 2,
          domain: EmailDomain.providers,
          emails: [_real, _real],
        ),
        EmailState(count: 2, emails: [_joao, _maria]),
      ],
      verify: (_) => expect(repository.requests, [
        (1, EmailDomain.reserved),
        (2, EmailDomain.reserved),
        (2, EmailDomain.providers),
        (2, EmailDomain.reserved),
      ]),
    );

    blocTest<EmailBloc, EmailState>(
      'changing the domain with nothing on screen only changes the option',
      build: build,
      act: (bloc) => bloc.add(const EmailDomainChanged(EmailDomain.providers)),
      expect: () => const [EmailState(domain: EmailDomain.providers)],
      verify: (_) => expect(repository.requests, isEmpty),
    );

    blocTest<EmailBloc, EmailState>(
      'clamps the amount to 1..maxCount',
      build: build,
      act: (bloc) => bloc
        ..add(const EmailCountChanged(5000))
        ..add(const EmailCountChanged(0)),
      expect: () => const [
        EmailState(count: EmailRepository.maxCount),
        EmailState(count: 1),
      ],
    );

    blocTest<EmailBloc, EmailState>(
      'clearing keeps the options',
      build: build,
      seed: () => const EmailState(
        count: 2,
        domain: EmailDomain.providers,
        emails: [_real, _real],
      ),
      act: (bloc) => bloc.add(const EmailCleared()),
      expect: () => const [EmailState(count: 2, domain: EmailDomain.providers)],
    );

    blocTest<EmailBloc, EmailState>(
      'exports the addresses on screen, named after the domains',
      build: build,
      seed: () => const EmailState(count: 2, emails: [_joao, _maria]),
      act: (bloc) => bloc.add(const EmailExportRequested(ExportFormat.csv)),
      expect: () => [
        const EmailState(
          count: 2,
          emails: [_joao, _maria],
          export: ExportStatus.saving,
        ),
        EmailState(
          count: 2,
          emails: const [_joao, _maria],
          export: ExportStatus.saved,
          savedTo: Uri.file('/tmp/emails-teste.csv'),
        ),
      ],
      verify: (_) {
        expect(dialog.saved.single.fileName, 'emails-teste.csv');
        expect(dialog.saved.single.mimeType, 'text/csv');
        expect(
          dialog.saved.single.text,
          'email\njoao.silva@example.com\nmcosta87@example.org\n',
        );
      },
    );

    blocTest<EmailBloc, EmailState>(
      'names a list at real providers after them',
      build: build,
      seed: () =>
          const EmailState(domain: EmailDomain.providers, emails: [_real]),
      act: (bloc) => bloc.add(const EmailExportRequested(ExportFormat.txt)),
      verify: (_) {
        expect(dialog.saved.single.fileName, 'emails-provedores.txt');
        expect(dialog.saved.single.text, 'ana.souza1990@gmail.com\n');
      },
    );

    blocTest<EmailBloc, EmailState>(
      'reports a cancelled export',
      build: () {
        dialog = FakeSaveDialog();
        return build();
      },
      seed: () => const EmailState(emails: [_joao]),
      act: (bloc) => bloc.add(const EmailExportRequested(ExportFormat.txt)),
      expect: () => const [
        EmailState(emails: [_joao], export: ExportStatus.saving),
        EmailState(emails: [_joao], export: ExportStatus.cancelled),
      ],
    );

    blocTest<EmailBloc, EmailState>(
      'reports a failed export',
      build: () {
        dialog = FakeSaveDialog(Exception('disk full'));
        return build();
      },
      seed: () => const EmailState(emails: [_joao]),
      act: (bloc) => bloc.add(const EmailExportRequested(ExportFormat.json)),
      expect: () => const [
        EmailState(emails: [_joao], export: ExportStatus.saving),
        EmailState(emails: [_joao], export: ExportStatus.failed),
      ],
    );

    blocTest<EmailBloc, EmailState>(
      'has nothing to export before generating',
      build: build,
      act: (bloc) => bloc.add(const EmailExportRequested(ExportFormat.csv)),
      expect: () => const <EmailState>[],
      verify: (_) => expect(dialog.saved, isEmpty),
    );
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cnpj/bloc/cnpj_bloc.dart';
import 'cnpj/data/cnpj_repository.dart';
import 'cpf/bloc/cpf_bloc.dart';
import 'cpf/data/cpf_repository.dart';
import 'credit_card/bloc/credit_card_bloc.dart';
import 'credit_card/data/credit_card_repository.dart';
import 'cron/bloc/cron_bloc.dart';
import 'cron/data/cron_repository.dart';
import 'email/bloc/email_bloc.dart';
import 'email/data/email_repository.dart';
import 'home/presentation/home_page.dart';
import 'image_generator/bloc/image_generator_bloc.dart';
import 'image_generator/data/image_download_repository.dart';
import 'image_generator/data/image_generator_repository.dart';
import 'license_plate/bloc/license_plate_bloc.dart';
import 'license_plate/data/license_plate_repository.dart';
import 'lorem/bloc/lorem_bloc.dart';
import 'lorem/data/lorem_repository.dart';
import 'name/bloc/name_bloc.dart';
import 'name/data/name_repository.dart';
import 'password/bloc/password_bloc.dart';
import 'password/data/password_history_repository.dart';
import 'password/data/password_repository.dart';
import 'phone/bloc/phone_bloc.dart';
import 'phone/data/phone_repository.dart';
import 'qr_code/bloc/qr_code_bloc.dart';
import 'qr_code/data/qr_code_download_repository.dart';
import 'qr_code/data/qr_code_repository.dart';
import 'shared/data/list_export_repository.dart';
import 'timestamp/bloc/timestamp_bloc.dart';
import 'timestamp/data/timestamp_repository.dart';
import 'uuid/bloc/uuid_bloc.dart';
import 'uuid/data/uuid_repository.dart';
import 'validator/bloc/validator_bloc.dart';
import 'validator/data/validator_repository.dart';
import 'video_generator/bloc/video_generator_bloc.dart';
import 'video_generator/data/video_download_repository.dart';
import 'video_generator/data/video_generator_repository.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => UuidRepository()),
        RepositoryProvider(create: (_) => CpfRepository()),
        RepositoryProvider(create: (_) => CnpjRepository()),
        RepositoryProvider(create: (_) => CreditCardRepository()),
        RepositoryProvider(create: (_) => NameRepository()),
        RepositoryProvider(create: (_) => EmailRepository()),
        RepositoryProvider(create: (_) => PhoneRepository()),
        RepositoryProvider(create: (_) => LicensePlateRepository()),
        RepositoryProvider(create: (_) => LoremRepository()),
        RepositoryProvider(create: (_) => PasswordRepository()),
        RepositoryProvider(create: (_) => PasswordHistoryRepository()),
        RepositoryProvider(create: (_) => CronRepository()),
        RepositoryProvider(create: (_) => TimestampRepository()),
        RepositoryProvider(create: (_) => QrCodeRepository()),
        RepositoryProvider(create: (_) => QrCodeDownloadRepository()),
        RepositoryProvider(create: (_) => ImageGeneratorRepository()),
        RepositoryProvider(create: (_) => ImageDownloadRepository()),
        RepositoryProvider(create: (_) => VideoGeneratorRepository()),
        RepositoryProvider(create: (_) => VideoDownloadRepository()),
        RepositoryProvider(create: (_) => ListExportRepository()),
        RepositoryProvider(create: (_) => const ValidatorRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => UuidBloc(context.read<UuidRepository>()),
          ),
          BlocProvider(
            create: (context) => CpfBloc(
              context.read<CpfRepository>(),
              context.read<ListExportRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => CnpjBloc(
              context.read<CnpjRepository>(),
              context.read<ListExportRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) =>
                ValidatorBloc(context.read<ValidatorRepository>()),
          ),
          BlocProvider(
            create: (context) => CreditCardBloc(
              context.read<CreditCardRepository>(),
              context.read<ListExportRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => NameBloc(
              context.read<NameRepository>(),
              context.read<ListExportRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => EmailBloc(
              context.read<EmailRepository>(),
              context.read<ListExportRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => PhoneBloc(
              context.read<PhoneRepository>(),
              context.read<ListExportRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => LicensePlateBloc(
              context.read<LicensePlateRepository>(),
              context.read<ListExportRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => LoremBloc(context.read<LoremRepository>()),
          ),
          BlocProvider(
            create: (context) => PasswordBloc(
              context.read<PasswordRepository>(),
              context.read<PasswordHistoryRepository>(),
            )..add(const PasswordHistoryRequested()),
          ),
          BlocProvider(
            create: (context) => CronBloc(context.read<CronRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                TimestampBloc(context.read<TimestampRepository>()),
          ),
          BlocProvider(
            create: (context) => QrCodeBloc(
              context.read<QrCodeRepository>(),
              context.read<QrCodeDownloadRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => ImageGeneratorBloc(
              context.read<ImageGeneratorRepository>(),
              context.read<ImageDownloadRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => VideoGeneratorBloc(
              context.read<VideoGeneratorRepository>(),
              context.read<VideoDownloadRepository>(),
            ),
          ),
        ],
        child: MaterialApp(
          title: appTitle,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          // A tap outside a text field puts the keyboard away on every page.
          // Flutter only does that for mouse clicks; on a phone the keyboard
          // stayed up, since a multi-line field's return key types a line
          // break and a numeric keyboard has no return key at all.
          builder: (context, child) => Actions(
            actions: {
              EditableTextTapOutsideIntent:
                  CallbackAction<EditableTextTapOutsideIntent>(
                    onInvoke: (intent) => intent.focusNode.unfocus(),
                  ),
            },
            child: child!,
          ),
          home: const HomePage(),
        ),
      ),
    );
  }
}

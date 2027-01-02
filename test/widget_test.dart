// Widget tests for the generator app shell and the feature pages.

import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_generator/cpf/presentation/cpf_page.dart';
import 'package:fake_generator/email/data/email_domain.dart';
import 'package:fake_generator/email/presentation/email_options.dart';
import 'package:fake_generator/main.dart';
import 'package:fake_generator/name/data/brazilian_names.dart';
import 'package:fake_generator/name/data/name_gender.dart';
import 'package:fake_generator/name/presentation/name_options.dart';
import 'package:fake_generator/shared/presentation/test_data_notice.dart';
import 'package:fake_generator/shared/presentation/two_pane_layout.dart';
import 'package:fake_generator/timestamp/data/timestamp_model.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  // The password page keeps its history with shared_preferences, whose
  // plugin is not registered in widget tests.
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('starts on the CPF page in the empty state', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Fake Generator'), findsOneWidget);
    expect(find.text('CPF'), findsWidgets);
    expect(find.text('Nenhum valor gerado ainda'), findsOneWidget);
  });

  testWidgets('says on both document generators that the numbers are '
      'fictitious test data', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text(TestDataNotice.documentsText), findsOneWidget);

    await _open(tester, 'CNPJ');
    expect(find.text(TestDataNotice.documentsText), findsOneWidget);
  });

  testWidgets('generating a UUID replaces the empty state', (tester) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'UUID v4');

    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum valor gerado ainda'), findsNothing);
    expect(
      find.byType(SelectableText),
      findsOneWidget,
      reason: 'the generated value should be rendered',
    );
  });

  testWidgets('clearing returns to the empty state', (tester) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'UUID v4');

    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum valor gerado ainda'), findsOneWidget);
  });

  testWidgets('generates placeholder text on the Lorem Ipsum page', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await _open(tester, 'Lorem');

    expect(find.text('Nenhum texto gerado ainda'), findsOneWidget);

    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum texto gerado ainda'), findsNothing);
    final generated = tester.widget<SelectableText>(
      find.byType(SelectableText),
    );
    expect(generated.data, startsWith('Lorem ipsum dolor sit amet'));
  });

  testWidgets('switching the Lorem unit resets the amount', (tester) async {
    await tester.pumpWidget(const MyApp());

    await _open(tester, 'Lorem');
    await tester.tap(find.text('Palavras'));
    await tester.pumpAndSettle();

    expect(find.text('Quantidade de palavras'), findsOneWidget);
    expect(find.widgetWithText(TextField, '50'), findsOneWidget);
  });

  testWidgets('generates a 16-character password by default', (tester) async {
    await tester.pumpWidget(const MyApp());

    await _open(tester, 'Senha');

    expect(find.text('Nenhuma senha gerada ainda'), findsOneWidget);

    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();

    expect(_shownPassword(tester), hasLength(16));
    expect(find.text('Gerar nova'), findsOneWidget);
  });

  testWidgets('uses only the special characters the user picks', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Senha');
    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();

    expect(_shownPassword(tester), matches(RegExp(r'^[A-Za-z0-9]{16}$')));
    final symbols = find.widgetWithText(
      CheckboxListTile,
      'Caracteres especiais',
    );
    expect(tester.widget<CheckboxListTile>(symbols).value, isTrue);
    final chips = tester.widgetList<FilterChip>(find.byType(FilterChip));
    expect(chips, hasLength(32));
    expect(chips.where((chip) => chip.selected), isEmpty);
    expect(find.textContaining('Nenhum selecionado'), findsOneWidget);

    await _tapVisible(tester, find.widgetWithText(FilterChip, '#'));
    await tester.pumpAndSettle();

    // The password on screen is regenerated with the new options.
    expect(_shownPassword(tester), matches(RegExp(r'^[A-Za-z0-9#]{16}$')));
    expect(_shownPassword(tester), contains('#'));
    expect(find.text('1 de 32 selecionados'), findsOneWidget);

    await _tapVisible(tester, find.text('Limpar seleção'));
    await tester.pumpAndSettle();

    expect(_shownPassword(tester), matches(RegExp(r'^[A-Za-z0-9]{16}$')));
    expect(find.textContaining('Nenhum selecionado'), findsOneWidget);
  });

  testWidgets('lists the generated passwords under Recentes', (tester) async {
    final clipboard = _mockClipboard(tester);
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Senha');
    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gerar nova'));
    await tester.pumpAndSettle();
    final latest = _shownPassword(tester);

    await tester.tap(find.text('Recentes'));
    await tester.pumpAndSettle();

    final entries = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(ListTile),
    );
    expect(entries, findsNWidgets(2));
    expect(
      find.descendant(of: entries.first, matching: find.text(latest)),
      findsOneWidget,
      reason: 'the newest password comes first',
    );

    // Picking one copies it and closes the list.
    await tester.tap(entries.first);
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(clipboard, [latest]);
    expect(find.text('Copiado para a área de transferência'), findsOneWidget);
  });

  testWidgets('converts a timestamp typed on the Timestamp page', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Timestamp');

    // The live clock, and examples to try while the field is empty.
    expect(find.byKey(const Key('timestamp-clock')), findsOneWidget);
    expect(find.text('Experimente'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '1700000000');
    await tester.pumpAndSettle();

    expect(find.text('Timestamp Unix em segundos'), findsOneWidget);
    expect(find.text('1700000000000'), findsOneWidget);
    // On a machine set to UTC (the CI runners) the local time row reads the same.
    expect(find.text('14/11/2023 22:13:20'), findsAtLeast(1));
    expect(find.text('2023-11-14T22:13:20.000Z'), findsOneWidget);
    expect(find.text('Experimente'), findsNothing);

    await tester.enterText(find.byType(TextField), 'amanhã');
    await tester.pumpAndSettle();

    expect(find.textContaining('Não reconheci “amanhã”'), findsOneWidget);
    expect(find.text('Experimente'), findsOneWidget);
  });

  testWidgets('reads a date without an offset as local time or UTC', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Timestamp');

    final example = find.text('27/11/2026 10:30');
    await tester.ensureVisible(example);
    await tester.tap(example);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, '27/11/2026 10:30'), findsOneWidget);
    expect(
      find.text('Data sem fuso horário, lida no horário local'),
      findsOneWidget,
    );
    expect(find.text('Ler a data como:'), findsOneWidget);

    final utc = find.descendant(
      of: find.byType(SegmentedButton<TimestampZone>),
      matching: find.text('UTC'),
    );
    await tester.ensureVisible(utc);
    await tester.tap(utc);
    await tester.pumpAndSettle();

    expect(find.text('Data sem fuso horário, lida como UTC'), findsOneWidget);
    expect(find.text('2026-11-27T10:30:00.000Z'), findsOneWidget);
    expect(find.text('1795775400'), findsOneWidget);
  });

  testWidgets('"Agora" converts the current time, and Limpar clears it', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Timestamp');

    await tester.tap(find.text('Agora').last);
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, matches(RegExp(r'^\d{10}$')));
    expect(find.text('Timestamp Unix em segundos'), findsOneWidget);

    await tester.tap(find.byTooltip('Limpar'));
    await tester.pumpAndSettle();

    expect(field.controller!.text, isEmpty);
    expect(find.text('Experimente'), findsOneWidget);
  });

  testWidgets('explains a cron expression as it is typed', (tester) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Cron');

    expect(find.text('Nenhuma expressão ainda'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '*/15 9-17 * * 1-5');
    await tester.pumpAndSettle();

    expect(
      find.text(
        '“A cada 15 minutos nas horas de 9 a 17, de segunda-feira a '
        'sexta-feira.”',
      ),
      findsOneWidget,
    );
    expect(find.text('Próximas execuções'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '*/15 25 * * 1-5');
    await tester.pumpAndSettle();

    expect(
      find.text('25 está fora do intervalo de hora: 0-23.'),
      findsOneWidget,
    );
    expect(find.text('Próximas execuções'), findsNothing);
  });

  testWidgets('generates, then clears, a random cron expression', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Cron');

    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text.split(' '), hasLength(5));
    expect(find.text('Gerar nova'), findsOneWidget);
    expect(find.text('Nenhuma expressão ainda'), findsNothing);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(field.controller!.text, isEmpty);
    expect(find.text('Nenhuma expressão ainda'), findsOneWidget);
  });

  testWidgets('uses a cron example picked from the list', (tester) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Cron');

    await tester.tap(find.text('Exemplos'));
    await tester.pumpAndSettle();
    final example = find.text('Dias úteis às 9h');
    await tester.scrollUntilVisible(
      example,
      100,
      scrollable: find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(example);
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(find.widgetWithText(TextField, '0 9 * * 1-5'), findsOneWidget);
    expect(
      find.text('“Às 09:00, de segunda-feira a sexta-feira.”'),
      findsOneWidget,
    );
  });

  testWidgets('spaces out cron fields typed or pasted together', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Cron');
    final field = find.byType(TextField);
    TextEditingController controller() =>
        tester.widget<TextField>(field).controller!;

    // Typed one character at a time, at the end.
    for (final char in '*/5****'.split('')) {
      await tester.enterText(field, controller().text + char);
    }
    await tester.pumpAndSettle();

    expect(controller().text, '*/5 * * * *');
    expect(find.text('“A cada 5 minutos.”'), findsOneWidget);

    // Pasted.
    await tester.enterText(field, '0 9**1-5');
    await tester.pumpAndSettle();

    expect(controller().text, '0 9 * * 1-5');
  });

  testWidgets('a cron field typed in front of another keeps growing', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Cron');
    await tester.enterText(find.byType(TextField), '* * * * *');
    await tester.pumpAndSettle();
    final controller = tester
        .widget<TextField>(find.byType(TextField))
        .controller!;

    // "1" typed at the start: the space goes in, the cursor stays before it.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '1* * * * *',
        selection: TextSelection.collapsed(offset: 1),
      ),
    );
    await tester.pump();

    expect(controller.text, '1 * * * * *');
    expect(controller.selection, const TextSelection.collapsed(offset: 1));

    // So the "5" typed next joins the same field.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '15 * * * * *',
        selection: TextSelection.collapsed(offset: 2),
      ),
    );
    await tester.pump();

    expect(controller.text, '15 * * * * *');
  });

  testWidgets('shows the values of the cron field being edited', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Cron');
    await tester.enterText(find.byType(TextField), '5 4 * * *');
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'hora'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.selection.textInside('5 4 * * *'), '4');
    expect(find.text('Referência · hora'), findsOneWidget);
    expect(find.text('0-23'), findsOneWidget);
  });

  testWidgets('draws a QR Code for the typed text', (tester) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'QR Code');

    expect(find.text('Nenhum QR Code ainda'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'HELLO WORLD');
    await tester.pumpAndSettle();

    expect(find.text('Nenhum QR Code ainda'), findsNothing);
    expect(find.bySemanticsLabel('QR Code de: HELLO WORLD'), findsOneWidget);
    expect(find.text('Versão 1 · 21×21 módulos · 11 bytes'), findsOneWidget);

    await tester.tap(find.text('H'));
    await tester.pumpAndSettle();

    expect(find.text('Versão 2 · 25×25 módulos · 11 bytes'), findsOneWidget);
  });

  testWidgets('generates, then clears, a sample QR Code content', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'QR Code');

    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isNotEmpty);
    expect(find.text('Gerar outro'), findsOneWidget);
    expect(find.textContaining('módulos'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(field.controller!.text, isEmpty);
    expect(find.text('Nenhum QR Code ainda'), findsOneWidget);
  });

  testWidgets('downloads the QR Code as a PNG instead of copying it', (
    tester,
  ) async {
    final dialog = _FakeFilePicker();
    FilePickerPlatform.instance = dialog;
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'QR Code');

    expect(find.text('Copiar'), findsNothing);
    final download = find.widgetWithText(OutlinedButton, 'Download');
    expect(tester.widget<OutlinedButton>(download).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'HELLO WORLD');
    await tester.pumpAndSettle();
    await tester.tap(download);
    await tester.pumpAndSettle();

    expect(dialog.saved.single.fileName, 'qrcode.png');
    expect(dialog.saved.single.mimeType, 'image/png');
    expect(
      find.text('QR Code salvo em ${Uri.file('/tmp/qrcode.png').toFilePath()}'),
      findsOneWidget,
    );
  });

  testWidgets('generates a psychedelic image at 1024×768 by default', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Imagem');

    expect(find.text('Nenhuma imagem ainda'), findsOneWidget);
    expect(_fieldText(tester, 'Largura (px)'), '1024');
    expect(_fieldText(tester, 'Altura (px)'), '768');

    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma imagem ainda'), findsNothing);
    expect(
      find.bySemanticsLabel('Imagem psicodélica de 1024×768 pixels'),
      findsOneWidget,
    );
    expect(find.text('Gerar outra'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma imagem ainda'), findsOneWidget);
  });

  testWidgets('sets the image size from the fields and the presets', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Imagem');

    await tester.enterText(
      find.widgetWithText(TextField, 'Largura (px)'),
      '9999',
    );
    await tester.pumpAndSettle();

    expect(_fieldText(tester, 'Largura (px)'), '4096', reason: 'clamped');

    await _tapVisible(tester, find.text('1920×1080'));
    await tester.pumpAndSettle();

    expect(_fieldText(tester, 'Largura (px)'), '1920');
    expect(_fieldText(tester, 'Altura (px)'), '1080');

    await _tapVisible(tester, find.text('Inverter'));
    await tester.pumpAndSettle();

    expect(_fieldText(tester, 'Largura (px)'), '1080');
    expect(_fieldText(tester, 'Altura (px)'), '1920');
    expect(find.text('1080 × 1920 pixels · PNG'), findsOneWidget);
  });

  testWidgets('downloads the image as a PNG at the chosen size', (
    tester,
  ) async {
    final dialog = _FakeFilePicker();
    FilePickerPlatform.instance = dialog;
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Imagem');

    final download = find.widgetWithText(OutlinedButton, 'Download');
    expect(tester.widget<OutlinedButton>(download).onPressed, isNull);

    await _tapVisible(tester, find.text('800×600'));
    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();
    await tester.tap(download);
    // The PNG is drawn in another isolate, which only runs in real time;
    // its answer is then delivered in the test's fake time, by a pump.
    for (var i = 0; i < 100 && dialog.saved.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(dialog.saved.single.fileName, 'imagem-800x600-1.png');
    expect(dialog.saved.single.mimeType, 'image/png');
    expect(
      find.text(
        'Imagem salva em ${Uri.file('/tmp/imagem-800x600-1.png').toFilePath()}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('generates a video, plays it and downloads it', (tester) async {
    final dialog = _FakeFilePicker();
    FilePickerPlatform.instance = dialog;
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Vídeo');

    expect(find.text('Nenhum vídeo ainda'), findsOneWidget);
    expect(find.text('Tempo para gerar'), findsOneWidget);
    expect(find.text('Tamanho do arquivo'), findsOneWidget);
    expect(_fieldText(tester, 'Duração (segundos)'), '5');
    expect(find.text('1920 × 1080 · 5 s · 30 fps · MOV'), findsOneWidget);

    final estimate = _estimatedSize(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Duração (segundos)'),
      '1',
    );
    await _tapVisible(tester, find.text('1:1 (1080×1080)'));
    await tester.pumpAndSettle();

    expect(find.text('1080 × 1080 · 1 s · 30 fps · MOV'), findsOneWidget);
    expect(_estimatedSize(tester), isNot(estimate));

    await _tapVisible(tester, find.text('Gerar'));
    await tester.pump();

    expect(find.text('Cancelar'), findsOneWidget);
    expect(find.text('Gerando o vídeo'), findsOneWidget);
    expect(find.textContaining('Gerando…'), findsOneWidget);

    await _waitFor(tester, find.text('Gerar outro'));
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel('Vídeo psicodélico de 1080×1080 pixels, 1 s'),
      findsOneWidget,
    );
    expect(
      find.textContaining('1080 × 1080 · 1 s · 30 fps · MOV · '),
      findsOneWidget,
    );
    expect(find.text('00:00 / 00:01'), findsOneWidget);

    await _tapVisible(tester, find.byTooltip('Reproduzir'));
    await tester.pump();
    expect(find.byTooltip('Pausar'), findsOneWidget);
    await tester.tap(find.byTooltip('Pausar'));
    await tester.pump();
    expect(find.byTooltip('Reproduzir'), findsOneWidget);

    await _tapVisible(tester, find.widgetWithText(OutlinedButton, 'Download'));
    await tester.pumpAndSettle();

    expect(dialog.saved.single.fileName, 'video-1080x1080-1.mov');
    expect(dialog.saved.single.mimeType, 'video/quicktime');
    expect(
      find.text(
        'Vídeo salvo em ${Uri.file('/tmp/video-1080x1080-1.mov').toFilePath()}',
      ),
      findsOneWidget,
    );

    // The same video in the other format, without rendering it again.
    await _tapVisible(tester, find.text('AVI'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.widgetWithText(OutlinedButton, 'Download'));
    await tester.pumpAndSettle();

    expect(dialog.saved.last.fileName, 'video-1080x1080-2.avi');
    expect(dialog.saved.last.mimeType, 'video/x-msvideo');
    expect(String.fromCharCodes(dialog.saved.last.bytes.sublist(0, 4)), 'RIFF');

    await _tapVisible(tester, find.text('MP4'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.widgetWithText(OutlinedButton, 'Download'));
    await tester.pumpAndSettle();

    expect(dialog.saved.last.fileName, 'video-1080x1080-3.mp4');
    expect(dialog.saved.last.mimeType, 'video/mp4');
    expect(
      String.fromCharCodes(dialog.saved.last.bytes.sublist(4, 12)),
      'ftypisom',
    );
  });

  testWidgets('cancels a video while it renders', (tester) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Vídeo');

    await _tapVisible(tester, find.text('Gerar'));
    await tester.pump();
    // Not _tapVisible: the loader spins until the video is cancelled, so
    // the page never settles before that.
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Gerar'), findsOneWidget);
    expect(find.text('Gerando o vídeo'), findsNothing);
    expect(find.textContaining('Gerando…'), findsNothing);
    expect(find.text('Nenhum vídeo ainda'), findsOneWidget);
    await _settleIsolates(tester);
  });

  testWidgets('navigates between generator features', (tester) async {
    await tester.pumpWidget(const MyApp());

    await _open(tester, 'CNPJ');

    expect(find.textContaining('Números de CNPJ fictícios'), findsOneWidget);
  });

  testWidgets('generates a list of CPFs from the chosen state', (tester) async {
    final clipboard = _mockClipboard(tester);
    await tester.pumpWidget(const MyApp());

    await tester.enterText(
      find.widgetWithText(TextField, 'Quantidade de CPFs'),
      '3',
    );
    await tester.ensureVisible(find.text('Qualquer estado'));
    await tester.tap(find.text('Qualquer estado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AC · Acre').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();

    final cpfs = RegExp(r'^\d{3}\.\d{3}\.\d{2}2-\d{2}$');
    final rows = find.byWidgetPredicate(
      (widget) => widget is Text && cpfs.hasMatch(widget.data ?? ''),
    );
    expect(rows, findsNWidgets(3));
    expect(find.text('Gerar novos'), findsOneWidget);
    expect(
      find.text('9º dígito 2: região fiscal de AC, AM, AP, PA, RO e RR'),
      findsOneWidget,
    );

    await tester.tap(find.text('Copiar'));
    await tester.pumpAndSettle();

    expect(clipboard.single.split('\n'), hasLength(3));

    await _tapVisible(tester, find.text('Com pontuação'));
    await tester.pumpAndSettle();

    expect(rows, findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            RegExp(r'^\d{8}2\d{2}$').hasMatch(widget.data ?? ''),
      ),
      findsNWidgets(3),
    );
  });

  testWidgets('generates an alphanumeric CNPJ', (tester) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'CNPJ');

    await _tapVisible(tester, find.text('Alfanumérico'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();

    final value = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(
      value.data,
      matches(RegExp(r'^[0-9A-Z]{2}\.[0-9A-Z]{3}\.[0-9A-Z]{3}/0001-\d{2}$')),
    );
    expect(value.data, matches(RegExp('[A-Z]')));
  });

  testWidgets('generates card numbers of the chosen brand', (tester) async {
    final clipboard = _mockClipboard(tester);
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Cartão');

    expect(find.text(TestDataNotice.cardsText), findsOneWidget);

    await _tapVisible(tester, find.text('Visa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('American Express').last);
    await tester.pumpAndSettle();
    expect(find.text('15 dígitos, começa com 34 ou 37'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Quantidade de cartões'),
      '3',
    );
    await _tapVisible(tester, find.text('Gerar'));
    await tester.pumpAndSettle();

    // Only the rows of the list: the "Com espaços" switch shows an example.
    Finder rows(String pattern) => find.descendant(
      of: find.byType(ListView),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text && RegExp(pattern).hasMatch(widget.data ?? ''),
      ),
    );
    expect(rows(r'^3[47]\d{2} \d{6} \d{5}$'), findsNWidgets(3));

    await tester.tap(find.text('Copiar'));
    await tester.pumpAndSettle();

    expect(clipboard.single.split('\n'), hasLength(3));

    await _tapVisible(tester, find.text('Com espaços'));
    await tester.pumpAndSettle();

    expect(rows(r'^3[47]\d{13}$'), findsNWidgets(3));
  });

  testWidgets('generates names of the chosen gender and copies them', (
    tester,
  ) async {
    final clipboard = _mockClipboard(tester);
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Nome');

    expect(find.text(TestDataNotice.namesText), findsOneWidget);
    expect(
      find.text(NameOptions.describeCombinations(NameGender.male)),
      findsOneWidget,
    );

    await _tapVisible(tester, find.text('Gerar'));
    await tester.pumpAndSettle();

    final male = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(
      BrazilianNames.male.any((name) => male.data!.startsWith('$name ')),
      isTrue,
      reason: male.data,
    );

    await tester.tap(find.text('Copiar'));
    await tester.pumpAndSettle();
    expect(clipboard, [male.data]);

    // Switching the gender regenerates the name on screen.
    await _tapVisible(tester, find.text('Feminino'));
    await tester.pumpAndSettle();

    expect(
      find.text(NameOptions.describeCombinations(NameGender.female)),
      findsOneWidget,
    );
    final female = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(
      BrazilianNames.female.any((name) => female.data!.startsWith('$name ')),
      isTrue,
      reason: female.data,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Quantidade de nomes'),
      '3',
    );
    await tester.pumpAndSettle();

    final rows = find.descendant(
      of: find.byType(ListView),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            BrazilianNames.female.any(
              (name) => (widget.data ?? '').startsWith('$name '),
            ),
      ),
    );
    expect(rows, findsNWidgets(3));
  });

  testWidgets('generates emails at reserved domains, or at real providers', (
    tester,
  ) async {
    final clipboard = _mockClipboard(tester);
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'E-mail');

    expect(find.text(TestDataNotice.emailsText), findsOneWidget);
    expect(
      find.text(EmailOptions.describeDomain(EmailDomain.reserved)),
      findsOneWidget,
    );

    await _tapVisible(tester, find.text('Gerar'));
    await tester.pumpAndSettle();

    final value = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(
      value.data,
      matches(RegExp(r'^[a-z0-9._-]+@example\.(com|net|org)$')),
    );

    await tester.tap(find.text('Copiar'));
    await tester.pumpAndSettle();
    expect(clipboard, [value.data]);

    // Switching the domains regenerates the address on screen.
    await _tapVisible(tester, find.text('Provedores'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Quantidade de e-mails'),
      '3',
    );
    await tester.pumpAndSettle();

    final rows = find.descendant(
      of: find.byType(ListView),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            EmailDomain.providers.domains.any(
              (domain) => (widget.data ?? '').endsWith('@$domain'),
            ),
      ),
    );
    expect(rows, findsNWidgets(3));
  });

  testWidgets('generates phones of a state and rewrites them in another '
      'format', (tester) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Telefone');

    expect(find.text(TestDataNotice.phonesText), findsOneWidget);

    await _tapVisible(tester, find.text('Qualquer estado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AP · Amapá').last);
    await tester.pumpAndSettle();
    expect(find.text('DDD 96'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Quantidade de telefones'),
      '3',
    );
    await _tapVisible(tester, find.text('Gerar'));
    await tester.pumpAndSettle();

    List<String> rows(String pattern) => [
      for (final text in tester.widgetList<Text>(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Text && RegExp(pattern).hasMatch(widget.data ?? ''),
          ),
        ),
      ))
        text.data!,
    ];
    final national = rows(r'^\(96\) 9[6-9]\d{3}-\d{4}$');
    expect(national, hasLength(3));

    await _tapVisible(tester, find.text('Nacional'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('E.164').last);
    await tester.pumpAndSettle();

    // The same numbers, written another way.
    expect(find.text('Como +5511987654321'), findsOneWidget);
    expect(rows(r'^\+5596\d{9}$'), [
      for (final phone in national) '+55${phone.replaceAll(RegExp(r'\D'), '')}',
    ]);

    await _tapVisible(tester, find.text('Fixo'));
    await tester.pumpAndSettle();

    expect(rows(r'^\+5596[2-5]\d{7}$'), hasLength(3));
  });

  testWidgets('generates plates and converts them between formats', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Placa');

    expect(find.text(TestDataNotice.platesText), findsOneWidget);

    await _tapVisible(tester, find.text('Qualquer estado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AP · Amapá').last);
    await tester.pumpAndSettle();
    expect(find.text('Séries NEI a NFB e QLN a QLT'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Quantidade de placas'),
      '3',
    );
    await _tapVisible(tester, find.text('Gerar'));
    await tester.pumpAndSettle();

    Finder rows(String pattern) => find.descendant(
      of: find.byType(ListView),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text && RegExp(pattern).hasMatch(widget.data ?? ''),
      ),
    );
    expect(rows(r'^(NE[I-Z]|NF[AB]|QL[N-T])\d[A-J]\d{2}$'), findsNWidgets(3));
    final mercosul = [
      for (final text in tester.widgetList<Text>(rows('^[A-Z]{3}\\d')))
        text.data!,
    ];

    await _tapVisible(tester, find.text('Antiga (cinza)'));
    await tester.pumpAndSettle();

    // The same plates, converted back: the fifth character is a digit again.
    final old = [
      for (final text in tester.widgetList<Text>(rows(r'^[A-Z]{3}-\d{4}$')))
        text.data!,
    ];
    expect(old, hasLength(3));
    for (var i = 0; i < 3; i++) {
      expect(
        mercosul[i],
        '${old[i].substring(0, 3)}${old[i][4]}${'ABCDEFGHIJ'[int.parse(old[i][5])]}'
        '${old[i].substring(6)}',
      );
    }

    await _tapVisible(tester, find.text('Com hífen'));
    await tester.pumpAndSettle();

    expect(rows(r'^[A-Z]{3}\d{4}$'), findsNWidgets(3));
  });

  testWidgets('exports the CPF list as CSV', (tester) async {
    final dialog = _FakeFilePicker();
    FilePickerPlatform.instance = dialog;
    await tester.pumpWidget(const MyApp());

    final export = find.widgetWithText(OutlinedButton, 'Exportar');
    expect(tester.widget<OutlinedButton>(export).onPressed, isNull);

    await tester.tap(find.text('Gerar'));
    await tester.pumpAndSettle();
    await tester.tap(export);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('CSV'));
    await tester.pumpAndSettle();

    expect(dialog.saved.single.fileName, 'cpfs.csv');
    expect(dialog.saved.single.mimeType, 'text/csv');
    expect(
      String.fromCharCodes(dialog.saved.single.bytes),
      matches(RegExp(r'^cpf\n\d{3}\.\d{3}\.\d{3}-\d{2}\n$')),
    );
    expect(
      find.text('Lista salva em ${Uri.file('/tmp/cpfs.csv').toFilePath()}'),
      findsOneWidget,
    );
  });

  testWidgets('validates CPFs and CNPJs as they are typed', (tester) async {
    // Tall enough for both verdicts to be on screen.
    _setSurface(const Size(800, 1000));
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Validar');

    expect(find.text('Nenhum valor para validar ainda'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      '123.456.789-00\n12.abc.345/01de-35',
    );
    await tester.pumpAndSettle();

    expect(find.text('CPF inválido'), findsOneWidget);
    expect(find.text('Com os dígitos certos: 123.456.789-09'), findsOneWidget);
    expect(find.text('CNPJ válido'), findsOneWidget);
    expect(find.text('12.ABC.345/01DE-35'), findsOneWidget);
    expect(find.text('1 válido'), findsOneWidget);
    expect(find.text('1 inválido'), findsOneWidget);
  });

  testWidgets('validates the example, then what is pasted', (tester) async {
    _mockClipboard(tester, paste: '11.222.333/0001-81');
    await tester.pumpWidget(const MyApp());
    await _open(tester, 'Validar');

    await tester.tap(find.text('Ver exemplo'));
    await tester.pumpAndSettle();

    expect(find.text('3 válidos'), findsOneWidget);
    expect(find.text('3 inválidos'), findsOneWidget);

    await tester.tap(find.text('Colar'));
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(TextField, '11.222.333/0001-81'),
      findsOneWidget,
    );
    expect(find.text('CNPJ válido'), findsOneWidget);
    expect(find.text('Numérico · Matriz · Raiz 11.222.333'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum valor para validar ainda'), findsOneWidget);
  });

  testWidgets(
    'a tap outside a text field puts the keyboard away',
    (tester) async {
      await tester.pumpWidget(const MyApp());
      await _open(tester, 'Validar');
      await tester.tap(find.byType(TextField));
      await tester.pump();

      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(find.text('Validar CPF e CNPJ'));
      await tester.pump();

      expect(tester.testTextInput.isVisible, isFalse);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).focusNode,
        isNot(predicate<FocusNode>((node) => node.hasFocus)),
      );
    },
    // Flutter already does this for a mouse click; the touch of a phone is
    // what needs the override in main.dart.
    variant: TargetPlatformVariant.mobile(),
  );

  testWidgets('a wide window lists every tool by section', (tester) async {
    _setSurface(const Size(1280, 800));
    await tester.pumpWidget(const MyApp());

    expect(find.byType(NavigationDrawer), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    for (final section in [
      'CPF e CNPJ',
      'Desenvolvimento',
      'Dados cadastrais',
      'Texto e mídia',
    ]) {
      expect(find.text(section), findsOneWidget);
    }

    await tester.tap(find.text('Cron'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma expressão ainda'), findsOneWidget);
  });

  // Alerts show in a strip at the foot of the page, so the buttons stay
  // usable while one is on screen. A one-line alert, shown the way every
  // page shows them (from the page's context); the test font's wide glyphs
  // would wrap the real messages on a phone.
  for (final size in const [Size(393, 852), Size(800, 600), Size(1280, 720)]) {
    testWidgets('shows alerts below the page, never over it, at '
        '${size.width.toInt()}×${size.height.toInt()}', (tester) async {
      _setSurface(size);
      await tester.pumpWidget(const MyApp());

      ScaffoldMessenger.of(tester.element(find.byType(CpfPage)))
          .showSnackBar(const SnackBar(content: Text('Salvo')));
      await tester.pumpAndSettle();

      final alert = tester.getRect(
        find
            .descendant(
              of: find.byType(SnackBar),
              matching: find.byType(Material),
            )
            .first,
      );
      final page = tester.getRect(find.byType(CpfPage));
      expect(alert.top, greaterThanOrEqualTo(page.bottom));
      expect(alert.left, greaterThanOrEqualTo(page.left));
      expect(alert.right, lessThanOrEqualTo(page.right));
      expect(alert.bottom, lessThanOrEqualTo(size.height));
      if (find.byType(NavigationBar).evaluate().isNotEmpty) {
        expect(
          alert.bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(NavigationBar)).top),
        );
      }
    });
  }

  group('16:9 window', () {
    const tools = [
      'CPF',
      'CNPJ',
      'Validar',
      'UUID v4',
      'Cron',
      'Timestamp',
      'Nome',
      'E-mail',
      'Telefone',
      'Senha',
      'Cartão',
      'Placa',
      'Lorem',
      'QR Code',
      'Imagem',
      'Vídeo',
    ];

    for (final size in const [Size(1280, 720), Size(1920, 1080)]) {
      testWidgets('lays out every page in two panes at '
          '${size.width.toInt()}×${size.height.toInt()}', (tester) async {
        _setSurface(size);
        await tester.pumpWidget(const MyApp());

        for (final tool in tools) {
          await _openInPanel(tester, tool);
          expect(find.byType(TwoPaneLayout), findsOneWidget, reason: tool);
          // The video renders in isolates, which need real time: its page
          // is laid out while rendering in its own tests.
          if (tool == 'Vídeo') continue;
          await tester.tap(
            find.text(switch (tool) {
              'Validar' => 'Ver exemplo',
              'Timestamp' => 'Agora',
              _ => 'Gerar',
            }).last,
          );
          // pumpAndSettle rethrows the overflow assertion, so reaching the
          // next tool means the page fits.
          await tester.pumpAndSettle();
        }
      });
    }

    testWidgets('shows the video beside the options while it renders and '
        'when it is done', (tester) async {
      _setSurface(const Size(1280, 720));
      await tester.pumpWidget(const MyApp());
      await _openInPanel(tester, 'Vídeo');
      await tester.enterText(
        find.widgetWithText(TextField, 'Duração (segundos)'),
        '1',
      );
      await tester.tap(find.text('Gerar'));
      // A pump reports the overflow assertion too, so passing it means the
      // page fits (pumpAndSettle would wait forever on the loader).
      await tester.pump();
      expect(find.text('Gerando o vídeo'), findsOneWidget);
      expect(find.textContaining('Gerando…'), findsOneWidget);

      await _waitFor(tester, find.text('Gerar outro'));
      await tester.pumpAndSettle();

      final options = tester.getRect(find.text('Proporção'));
      final player = tester.getRect(
        find.bySemanticsLabel('Vídeo psicodélico de 1920×1080 pixels, 1 s'),
      );
      expect(player.left, greaterThan(options.right));
      // As wide as the result pane: the rest of the window beside the
      // options.
      expect(player.right, closeTo(1280 - 24, 1));
      expect(find.byTooltip('Reproduzir'), findsOneWidget);
    });

    // The second is what is left of 1280×720 inside the frame of the window
    // Windows opens.
    for (final size in const [Size(1280, 720), Size(1264, 681)]) {
      testWidgets('lists every tool in the side panel without scrolling at '
          '${size.width.toInt()}×${size.height.toInt()}', (tester) async {
        _setSurface(size);
        await tester.pumpWidget(const MyApp());

        final panel = find.byType(NavigationDrawer);
        final last = find.descendant(
          of: panel,
          matching: find.text(tools.last),
        );
        expect(tester.getRect(last).bottom, lessThan(size.height));
        final scrollable = tester.state<ScrollableState>(
          find.descendant(of: panel, matching: find.byType(Scrollable)),
        );
        expect(scrollable.position.maxScrollExtent, 0);
      }, variant: TargetPlatformVariant.desktop());
    }

    testWidgets('keeps the rows of the side panel tall enough to touch', (
      tester,
    ) async {
      // A landscape iPad, where the tools do not fit at that height.
      _setSurface(const Size(1024, 768));
      await tester.pumpWidget(const MyApp());

      double top(String tool) => tester
          .getRect(
            find.descendant(
              of: find.byType(NavigationDrawer),
              matching: find.text(tool),
            ),
          )
          .top;
      expect(top('CNPJ') - top('CPF'), 44);

      await _openInPanel(tester, tools.last);
      expect(find.text('Proporção'), findsOneWidget);
    }, variant: TargetPlatformVariant.mobile());

    testWidgets('shows the CPF list beside the options, filling the height', (
      tester,
    ) async {
      _setSurface(const Size(1280, 720));
      await tester.pumpWidget(const MyApp());

      await tester.enterText(
        find.widgetWithText(TextField, 'Quantidade de CPFs'),
        '50',
      );
      await tester.tap(find.text('Gerar'));
      await tester.pumpAndSettle();

      final list = tester.getRect(find.byType(ListView).last);
      final options = tester.getRect(find.text('Estado de emissão'));
      expect(list.left, greaterThan(options.right));
      expect(list.height, greaterThan(500));
    });

    testWidgets('shows the verdicts beside the pasted values', (tester) async {
      _setSurface(const Size(1280, 720));
      await tester.pumpWidget(const MyApp());
      await _openInPanel(tester, 'Validar');

      await tester.enterText(find.byType(TextField), '123.456.789-09');
      await tester.pumpAndSettle();

      final field = tester.getRect(find.byType(TextField));
      final verdict = tester.getRect(find.text('1 válido'));
      expect(verdict.left, greaterThan(field.right));
      // The field fills the pane, down to the actions under it.
      final paste = tester.getRect(find.widgetWithText(FilledButton, 'Colar'));
      expect(paste.top - field.bottom, closeTo(16, 0.5));
    });
  });

  testWidgets('keeps a single column in the 800×600 window', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(TwoPaneLayout), findsNothing);
  });

  group('phone-sized window', () {
    // Roughly an iPhone 15 in logical pixels.
    setUp(() => _setSurface(const Size(393, 852)));

    testWidgets('keeps the documents in a bottom bar', (tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(NavigationDrawer), findsNothing);
      for (final label in ['CPF', 'CNPJ', 'Validar', 'Mais']) {
        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('navigates from the bottom bar', (tester) async {
      await tester.pumpWidget(const MyApp());

      await tester.tap(find.text('CNPJ'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Números de CNPJ fictícios'), findsOneWidget);
    });

    testWidgets('opens the other tools from "Mais"', (tester) async {
      await tester.pumpWidget(const MyApp());

      await tester.tap(find.text('Mais'));
      await tester.pumpAndSettle();

      expect(find.text('Desenvolvimento'), findsOneWidget);
      expect(find.text('Dados cadastrais'), findsOneWidget);
      expect(find.text('Texto e mídia'), findsOneWidget);

      await tester.tap(find.text('Cron'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Nenhuma expressão ainda'), findsOneWidget);
    });

    testWidgets('lists every other tool under "Mais" without scrolling', (
      tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.tap(find.text('Mais'));
      await tester.pumpAndSettle();

      final last = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Vídeo'),
      );
      expect(tester.getRect(last).bottom, lessThan(852));
    });

    testWidgets('keeps the bottom bar above the keyboard', (tester) async {
      await tester.pumpWidget(const MyApp());
      await _openOnPhone(tester, 'Validar');
      await tester.tap(find.byType(TextField));
      _showKeyboard(tester, height: 336);
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byType(NavigationBar)).bottom, 852 - 336);

      // The page can be left while typing.
      await _openOnPhone(tester, 'CPF');

      expect(find.text('Nenhum valor gerado ainda'), findsOneWidget);
    });

    testWidgets('fits every page with a text field above the keyboard', (
      tester,
    ) async {
      // iPhone SE (2nd and 3rd gen): the shortest screen left once the
      // keyboard and the bottom bar are both up.
      _setSurface(const Size(375, 667));
      _showKeyboard(tester, height: 260);
      await tester.pumpWidget(const MyApp());

      for (final tool in [
        'CPF',
        'CNPJ',
        'Validar',
        'Cron',
        'Timestamp',
        'Lorem',
        'QR Code',
        'Imagem',
        'Vídeo',
      ]) {
        await _openOnPhone(tester, tool);
        final field = find.byType(TextField).first;
        await tester.ensureVisible(field);
        await tester.pumpAndSettle();
        await tester.tap(field);
        // pumpAndSettle rethrows the overflow assertion, as above.
        await tester.pumpAndSettle();
      }
    });

    testWidgets('lays out every page without overflowing', (tester) async {
      await tester.pumpWidget(const MyApp());

      for (final tool in [
        'CPF',
        'CNPJ',
        'Validar',
        'UUID v4',
        'Cron',
        'Timestamp',
        'Nome',
        'E-mail',
        'Telefone',
        'Senha',
        'Cartão',
        'Placa',
        'Lorem',
        'QR Code',
        'Imagem',
        'Vídeo',
      ]) {
        await _openOnPhone(tester, tool);
        // The video renders in isolates, which need real time: its pages
        // are laid out while rendering in their own tests below.
        if (tool == 'Vídeo') continue;
        await tester.tap(
          find.text(switch (tool) {
            'Validar' => 'Ver exemplo',
            'Timestamp' => 'Agora',
            _ => 'Gerar',
          }).last,
        );
        await tester.pumpAndSettle();
        // pumpAndSettle rethrows the overflow assertion raised by a Row or
        // Column that does not fit, so reaching here means the page fits.
      }
    });

    testWidgets('lays out the video page while it renders', (tester) async {
      await tester.pumpWidget(const MyApp());
      await _openOnPhone(tester, 'Vídeo');

      await tester.tap(find.text('Gerar'));
      // A pump reports the overflow assertion too; pumpAndSettle would
      // wait forever on the loader.
      await tester.pump();
      expect(find.text('Gerando o vídeo'), findsOneWidget);
      expect(find.textContaining('Gerando…'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await _settleIsolates(tester);
    });

    testWidgets('the generate button keeps a single-line label', (
      tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.tap(find.text('Gerar'));
      await tester.pumpAndSettle();

      // "Gerar novo" is the longest label, and the one that used to collapse
      // into a column of single letters when the three actions shared a Row.
      final label = find.descendant(
        of: find.byType(FilledButton),
        matching: find.text('Gerar novo'),
      );
      final size = tester.getSize(label);

      expect(size.height, lessThan(32), reason: 'the label must not wrap');
      expect(size.width, greaterThan(size.height));
    });

    testWidgets('shows the recent passwords in a bottom sheet', (tester) async {
      _setSurface(const Size(320, 568));
      await tester.pumpWidget(const MyApp());
      await _openOnPhone(tester, 'Senha');
      await tester.tap(find.text('Gerar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Recentes'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(_shownPassword(tester)),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Limpar'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Nenhuma senha gerada ainda'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('fits the narrowest phone still in use', (tester) async {
      // iPhone SE (1st gen) width: the tightest layout the app has to survive.
      _setSurface(const Size(320, 568));
      await tester.pumpWidget(const MyApp());
      // The QR Code page is the tallest: the code alone is as wide as the
      // screen.
      await _openOnPhone(tester, 'QR Code');
      await tester.tap(find.text('Gerar'));
      await tester.pumpAndSettle();
      // The CNPJ page has the most actions: Gerar, Copiar, Exportar, Limpar.
      await _openOnPhone(tester, 'CNPJ');
      await tester.tap(find.text('Gerar'));
      await tester.pumpAndSettle();

      final label = find.descendant(
        of: find.byType(FilledButton),
        matching: find.text('Gerar novo'),
      );
      expect(tester.getSize(label).height, lessThan(32));
    });
  });
}

/// Scrolls [finder] into view, then taps it.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

/// Lets real time pass, a pump at a time, until [finder] finds something:
/// a video renders in isolates, which only run in real time, and their
/// results are then delivered in the test's fake time by a pump.
Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 90),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!tester.any(finder)) {
    if (DateTime.now().isAfter(deadline)) fail('Timed out waiting for $finder');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

/// Gives isolates of a cancelled video the real time they need to start,
/// so they are stopped as soon as they do instead of rendering on.
Future<void> _settleIsolates(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

/// The estimated size shown on the video page.
String _estimatedSize(WidgetTester tester) =>
    tester.widget<Text>(find.textContaining(RegExp(r'^≈ [\d,]+ MB$'))).data!;

/// The text in the [TextField] labelled [label].
String _fieldText(WidgetTester tester, String label) => tester
    .widget<TextField>(find.widgetWithText(TextField, label))
    .controller!
    .text;

/// Opens [tool] from the side navigation of a wide window. The rail scrolls
/// when the window is too short for every tool.
Future<void> _open(WidgetTester tester, String tool) async {
  final entry = find.descendant(
    of: find.byType(NavigationRail),
    matching: find.text(tool),
  );
  await tester.ensureVisible(entry);
  await tester.pumpAndSettle();
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

/// Opens [tool] from the side panel of a wide window. The panel scrolls on
/// touch platforms, where the rows keep their height in a short window.
Future<void> _openInPanel(WidgetTester tester, String tool) async {
  await _tapVisible(
    tester,
    find.descendant(
      of: find.byType(NavigationDrawer),
      matching: find.text(tool, skipOffstage: false),
      skipOffstage: false,
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens [tool] on a phone: straight from the bottom bar, or through "Mais".
Future<void> _openOnPhone(WidgetTester tester, String tool) async {
  final inBar = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(tool),
  );
  if (tester.any(inBar)) {
    await tester.tap(inBar);
  } else {
    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    // The sheet's list builds only the rows near its window, so on a short
    // screen (the keyboard up) the later tools are scrolled to.
    final sheet = find.byType(BottomSheet);
    final entry = find.descendant(of: sheet, matching: find.text(tool));
    await tester.scrollUntilVisible(
      entry,
      100,
      scrollable: find.descendant(of: sheet, matching: find.byType(Scrollable)),
    );
    await tester.pumpAndSettle();
    await tester.tap(entry);
  }
  await tester.pumpAndSettle();
}

/// Stands in for the native "save as" dialog: records each save and answers
/// as if the user picked `/tmp/<suggested name>`.
class _FakeFilePicker extends FilePickerPlatform {
  final saved = <({String fileName, String mimeType, Uint8List bytes})>[];

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    saved.add((fileName: fileName, mimeType: mimeType, bytes: bytes));
    return Uri.file('/tmp/$fileName');
  }
}

/// Answers the clipboard channel, which has no platform behind it in tests
/// (a copy would never complete), and returns the texts copied. A paste
/// reads [paste].
List<String> _mockClipboard(WidgetTester tester, {String? paste}) {
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      if (call.method == 'Clipboard.getData' && paste != null) {
        return {'text': paste};
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return copied;
}

/// The password shown on the password page.
String _shownPassword(WidgetTester tester) =>
    tester.widget<SelectableText>(find.byType(SelectableText)).data!;

/// Stands in for an on-screen keyboard [height] logical pixels tall, up for
/// the rest of the test.
void _showKeyboard(WidgetTester tester, {required double height}) {
  tester.view.viewInsets = FakeViewPadding(
    bottom: height * tester.view.devicePixelRatio,
  );
  addTearDown(tester.view.resetViewInsets);
}

/// Pins the test window to [size] for the duration of the test.
void _setSurface(Size size) {
  final view =
      TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!;
  view.devicePixelRatio = 1;
  view.physicalSize = size;
  addTearDown(view.resetPhysicalSize);
  addTearDown(view.resetDevicePixelRatio);
}

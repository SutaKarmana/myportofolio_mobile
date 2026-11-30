import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

const _educationPath = '/api/v1/education/';

http.Response _jsonResponse(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, dynamic> _savedEducation(http.Request request) {
  expect(request.method, 'POST');
  expect(request.url.path, _educationPath);
  expect(request.headers['authorization'], 'Token education-test-token');
  return {
    ...jsonDecode(request.body) as Map<String, dynamic>,
    'id': '218c50d8-6260-4f9b-8713-9ead257bc51f',
  };
}

Future<void> _pumpForm(
  WidgetTester tester, {
  http.Response Function(http.Request request)? respond,
}) async {
  final client = MockClient(
    (request) async =>
        respond?.call(request) ?? _jsonResponse(_savedEducation(request), 201),
  );
  addTearDown(client.close);
  final api = ApiClient(client: client);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider<AuthState>(
          create: (_) => AuthState(api, initialToken: 'education-test-token'),
        ),
      ],
      child: const MaterialApp(home: EducationFormPage()),
    ),
  );
}

Future<void> _fillRequiredFields(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'Universitas Indonesia');
  await tester.enterText(fields.at(1), 'Sistem Informasi');
  await tester.enterText(fields.at(2), '2025');
  await tester.ensureVisible(fields.at(4));
  await tester.enterText(fields.at(4), 'Riwayat pendidikan');
}

void main() {
  testWidgets('Perkiraan durasi mengikuti perubahan tahun secara langsung', (
    tester,
  ) async {
    await _pumpForm(tester);
    await _fillRequiredFields(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(3), '2029');
    await tester.pumpAndSettle();
    const fourYears = 'Perkiraan durasi: 4 tahun';
    expect(find.text(fourYears), findsOneWidget);

    await tester.enterText(fields.at(2), '2030');
    await tester.pumpAndSettle();
    expect(find.text(fourYears), findsNothing);

    await tester.enterText(fields.at(2), '2026');
    await tester.pumpAndSettle();
    const threeYears = 'Perkiraan durasi: 3 tahun';
    expect(find.text(threeYears), findsOneWidget);

    final save = find.text('Simpan');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.textContaining(threeYears)),
      findsOneWidget,
    );
  });

  testWidgets('Form edukasi menolak isian wajib dan urutan tahun yang salah', (
    tester,
  ) async {
    await _pumpForm(tester);
    final fields = find.byType(TextFormField);
    final save = find.text('Simpan');

    await tester.enterText(fields.at(0), '   ');
    await tester.enterText(fields.at(2), '20');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Institusi wajib diisi.'), findsOneWidget);
    expect(find.text('Program studi wajib diisi.'), findsOneWidget);
    expect(find.text('Masukkan tahun dalam empat digit.'), findsOneWidget);
    expect(find.text('Deskripsi wajib diisi.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.enterText(fields.at(0), 'Universitas Indonesia');
    await tester.enterText(fields.at(1), 'Sistem Informasi');
    await tester.enterText(fields.at(2), '2025');
    await tester.enterText(fields.at(3), '2024');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(
      find.text('Tahun selesai tidak boleh sebelum tahun mulai.'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Batas 255 karakter berlaku untuk institusi dan program studi', (
    tester,
  ) async {
    await _pumpForm(tester);
    final fields = find.byType(TextFormField);
    final save = find.text('Simpan');

    await tester.enterText(fields.at(0), 'A' * 256);
    await tester.enterText(fields.at(1), 'B' * 256);
    await tester.enterText(fields.at(2), '2025');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Institusi maksimal 255 karakter.'), findsOneWidget);
    expect(find.text('Program studi maksimal 255 karakter.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.enterText(fields.at(0), ' ${'A' * 255} ');
    await tester.enterText(fields.at(1), '🎓' * 255);
    await tester.enterText(fields.at(4), 'Riwayat pendidikan');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Edukasi berhasil disimpan'), findsOneWidget);
  });

  testWidgets('Form edukasi bisa disimpan dari layar sempit dengan keyboard', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewInsets);

    await _pumpForm(tester);
    await _fillRequiredFields(tester);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    final save = find.text('Simpan');
    await tester.ensureVisible(save);
    await tester.tap(save);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    expect(find.text('Edukasi berhasil disimpan'), findsOneWidget);
    expect(
      find.text(
        'Institusi: Universitas Indonesia\n'
        'Program Studi: Sistem Informasi\n'
        'Tahun Mulai: 2025\n'
        'Tahun Selesai: Masih berlangsung\n'
        'Deskripsi: Riwayat pendidikan',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    final fields = find.byType(EditableText);
    expect(
      tester
          .widgetList<EditableText>(fields)
          .map((field) => field.controller.text),
      everyElement(''),
    );
  });

  testWidgets('Simpan membawa entri baru ke daftar setelah konfirmasi', (
    tester,
  ) async {
    Map<String, dynamic>? saved;
    await _pumpForm(
      tester,
      respond: (request) {
        if (request.method == 'GET') {
          expect(request.url.path, _educationPath);
          expect(request.headers['authorization'], isNull);
          expect(saved, isNotNull);
          return _jsonResponse([saved], 200);
        }
        saved = _savedEducation(request);
        expect(
          saved,
          containsPair('thumbnail', 'https://example.com/education.png'),
        );
        return _jsonResponse(saved!, 201);
      },
    );
    await _fillRequiredFields(tester);
    final thumbnail = find.byType(TextFormField).at(5);
    await tester.enterText(thumbnail, 'contoh-gambar');
    final save = find.text('Simpan');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
      find.text('Masukkan URL gambar dengan http:// atau https://.'),
      findsOneWidget,
    );
    expect(saved, isNull);

    await tester.enterText(thumbnail, 'https://example.com/education.png');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Edukasi'), findsOneWidget);
    expect(find.text('Universitas Indonesia'), findsOneWidget);
  });

  testWidgets('Respons 401 membuka login lagi dan mempertahankan isian', (
    tester,
  ) async {
    final requests = <String>[];
    await _pumpForm(
      tester,
      respond: (request) {
        requests.add(request.url.path);
        return _jsonResponse({'detail': 'Invalid token.'}, 401);
      },
    );
    await _fillRequiredFields(tester);
    final save = find.text('Simpan');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(requests, [_educationPath, '/api/v1/auth/logout/']);
    expect(find.text('Username'), findsOneWidget);
    expect(
      tester.element(find.text('Username')).read<AuthState>().isLoggedIn,
      isFalse,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(find.text('Riwayat pendidikan'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
  });
}

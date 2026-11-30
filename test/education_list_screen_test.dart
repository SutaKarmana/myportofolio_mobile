import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Filter edukasi menampilkan status dan bertahan saat refresh', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    const ongoing = {
      'institusi': 'Universitas Indonesia',
      'program': 'Sistem Informasi',
      'description': 'Pendidikan sarjana',
      'started_year': 2025,
    };
    const completed = {
      'institusi': 'SMA Contoh',
      'program': 'Pendidikan menengah',
      'description': 'Pendidikan menengah atas',
      'started_year': 2022,
      'ended_year': 2025,
    };
    var entries = [ongoing, completed];
    var listRequests = 0;
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/education/');
      listRequests++;
      return http.Response(jsonEncode(entries), 200);
    });
    addTearDown(client.close);
    final api = ApiClient(client: client);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: api),
          ChangeNotifierProvider<AuthState>(create: (_) => AuthState(api)),
        ],
        child: const MaterialApp(home: EducationListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Semua (2)'), findsOneWidget);
    expect(find.text('Berlangsung (1)'), findsOneWidget);
    expect(find.text('Selesai (1)'), findsOneWidget);
    expect(find.text('Berlangsung'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);

    await tester.tap(find.text('Berlangsung (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(find.text('SMA Contoh'), findsNothing);

    await tester.tap(find.text('Selesai (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Universitas Indonesia'), findsNothing);
    expect(find.text('SMA Contoh'), findsOneWidget);
    expect(listRequests, 1);

    entries = [ongoing];
    await tester.drag(find.byType(ListView), const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(listRequests, 2);
    final completedChip = find.widgetWithText(ChoiceChip, 'Selesai (0)');
    expect(tester.widget<ChoiceChip>(completedChip).selected, isTrue);
    expect(find.text('Belum ada edukasi dengan status ini.'), findsOneWidget);

    await tester.tap(find.text('Semua (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(listRequests, 2);
  });
}

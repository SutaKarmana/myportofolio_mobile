import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Login menampilkan error koneksi dan dapat dicoba kembali', (
    tester,
  ) async {
    var attempts = 0;
    final client = MockClient((request) async {
      attempts++;
      if (attempts == 1) throw http.ClientException('Koneksi gagal');
      expect(jsonDecode(request.body)['username'], 'Suta');
      return http.Response('{"token":"token-uji"}', 200);
    });
    addTearDown(client.close);
    final api = ApiClient(client: client);
    final auth = AuthState(api);
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: api),
          ChangeNotifierProvider<AuthState>.value(value: auth),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
              ),
              child: const Text('Buka login'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka login'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), ' Suta ');
    await tester.enterText(find.byType(TextFormField).at(1), 'kata-sandi-uji');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Tidak dapat terhubung ke server Django'),
      findsOneWidget,
    );
    expect(auth.isLoggedIn, isFalse);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(auth.isLoggedIn, isTrue);
    expect(find.text('Buka login'), findsOneWidget);
  });

  testWidgets('Login menampilkan pesan saat kredensial ditolak', (
    tester,
  ) async {
    final client = MockClient((_) async => http.Response('{}', 400));
    addTearDown(client.close);
    final api = ApiClient(client: client);
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthState>(
        create: (_) => AuthState(api),
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'Suta');
    await tester.enterText(find.byType(TextFormField).at(1), 'salah');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('Username atau password tidak sesuai.'), findsOneWidget);
  });
}

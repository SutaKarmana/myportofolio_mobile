import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';

void main() {
  const backend = 'http://127.0.0.1:8001';
  const images = {
    '/static/img/logo.jpg': '$backend/static/img/logo.jpg',
    'https://example.com/logo.jpg': 'https://example.com/logo.jpg',
    '': null,
  };

  for (final image in images.entries) {
    testWidgets('Detail edukasi menampilkan thumbnail ${image.key}', (
      tester,
    ) async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'id': 'edukasi-uji',
            'institusi': 'Sekolah Contoh',
            'program': 'Pendidikan menengah',
            'description': 'Riwayat pendidikan.',
            'started_year': 2022,
            'thumbnail': image.key,
          }),
          200,
        ),
      );
      addTearDown(client.close);
      await tester.pumpWidget(
        Provider<ApiClient>.value(
          value: ApiClient(client: client, baseUrl: backend),
          child: const MaterialApp(
            home: EducationDetailScreen(educationId: 'edukasi-uji'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final thumbnail = find.byType(Image);
      final expectedUrl = image.value;
      if (expectedUrl == null) {
        expect(thumbnail, findsNothing);
        return;
      }

      final provider = tester.widget<Image>(thumbnail).image as NetworkImage;
      expect(provider.url, expectedUrl);
      expect(provider.webHtmlElementStrategy, WebHtmlElementStrategy.fallback);
    });
  }
}

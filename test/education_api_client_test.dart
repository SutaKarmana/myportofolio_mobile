import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

const _baseUrl = 'http://localhost:8000';
const _educationPath = '/api/v1/education/';
const _educationId = '28dd87cf-e63b-4919-a5f4-dea441bc4f76';
const _token = 'education-test-token';
const _draft = Education(
  id: 'id-yang-tidak-boleh-dikirim',
  institusi: 'Universitas Indonesia',
  program: 'Sistem Informasi',
  description: 'Riwayat pendidikan – aktif',
  startedYear: 2025,
);

const _ongoingEducation = {
  'id': _educationId,
  'institusi': 'Universitas Indonesia',
  'program': 'Sistem Informasi',
  'description': 'Riwayat pendidikan – aktif',
  'started_year': 2025,
  'ended_year': null,
  'thumbnail': null,
};

ApiClient _apiWith(http.Response Function(http.Request) respond) {
  final client = MockClient((request) async => respond(request));
  addTearDown(client.close);
  return ApiClient(client: client, baseUrl: _baseUrl);
}

http.Response _json(Object body, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  group('GET Edukasi', () {
    test('daftar publik memetakan UTF-8 dan nilai opsional', () async {
      final api = _apiWith((request) {
        expect(request.method, 'GET');
        expect(request.url, Uri.parse('$_baseUrl$_educationPath'));
        expect(request.headers['accept'], 'application/json');
        expect(request.headers, isNot(contains('authorization')));
        return _json([_ongoingEducation], 200);
      });

      final education = (await api.getEducations()).single;
      expect(education.id, _educationId);
      expect(education.institusi, 'Universitas Indonesia');
      expect(education.program, 'Sistem Informasi');
      expect(education.description, 'Riwayat pendidikan – aktif');
      expect(education.startedYear, 2025);
      expect(education.endedYear, isNull);
      expect(education.thumbnail, isEmpty);
    });

    test('daftar kosong tetap dikembalikan sebagai list kosong', () async {
      final api = _apiWith((_) => _json([], 200));
      expect(await api.getEducations(), isEmpty);
    });

    test('detail publik mengambil tahun selesai dan URL gambar', () async {
      final api = _apiWith((request) {
        expect(request.method, 'GET');
        expect(request.url.path, '$_educationPath$_educationId/');
        expect(request.headers, isNot(contains('authorization')));
        return _json({
          ..._ongoingEducation,
          'ended_year': 2029,
          'thumbnail': 'https://example.com/kampus.png',
        }, 200);
      });

      final education = await api.getEducation(_educationId);
      expect(education.id, _educationId);
      expect(education.endedYear, 2029);
      expect(education.thumbnail, 'https://example.com/kampus.png');
    });

    test('detail yang tidak ditemukan melempar ApiException 404', () async {
      final api = _apiWith((_) => _json({'detail': 'Not found.'}, 404));
      await expectLater(
        api.getEducation(_educationId),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'status',
            404,
          ),
        ),
      );
    });
  });

  group('POST Edukasi', () {
    test('mengirim token dan JSON snake_case tanpa ID klien', () async {
      final api = _apiWith((request) {
        expect(request.method, 'POST');
        expect(request.url, Uri.parse('$_baseUrl$_educationPath'));
        expect(request.headers['authorization'], 'Token $_token');
        expect(
          request.headers['content-type'],
          'application/json; charset=UTF-8',
        );
        expect(jsonDecode(utf8.decode(request.bodyBytes)), {
          'institusi': 'Universitas Indonesia',
          'program': 'Sistem Informasi',
          'description': 'Riwayat pendidikan – aktif',
          'started_year': 2025,
          'ended_year': null,
          'thumbnail': '',
        });
        return _json(_ongoingEducation, 201);
      });

      final saved = await api.createEducation(_draft, token: _token);
      expect(saved.id, _educationId);
      expect(saved.startedYear, _draft.startedYear);
    });

    for (final status in [400, 401, 403]) {
      test('respons $status diteruskan sebagai ApiException', () async {
        const body = '{"detail":"Request ditolak."}';
        final api = _apiWith((_) => http.Response(body, status));
        await expectLater(
          api.createEducation(_draft, token: _token),
          throwsA(
            isA<ApiException>()
                .having((error) => error.statusCode, 'status', status)
                .having((error) => error.message, 'response body', body),
          ),
        );
      });
    }
  });
}

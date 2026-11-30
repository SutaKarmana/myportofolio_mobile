import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show ClientException;
import 'package:myportofolio_mobile/services/api_client.dart';

/// Holds the in-memory authentication token for the current session.
class AuthState extends ChangeNotifier {
  AuthState(this._apiClient, {String? initialToken}) : _token = initialToken;

  final ApiClient _apiClient;
  String? _token;
  String? _username;

  String? get token => _token;
  String? get username => _username;
  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    _token = await _apiClient.obtainToken(username, password);
    _username = username;
    notifyListeners();
  }

  Future<void> logout() async {
    final current = _token;
    if (current == null) return;

    try {
      await _apiClient.logout(token: current);
    } on ApiException {
      // Sesi lokal tetap diakhiri jika permintaan ke server gagal.
    } on ClientException {
      // Sesi lokal juga tetap diakhiri jika koneksi terputus.
    } finally {
      _token = null;
      _username = null;
      notifyListeners();
    }
  }
}

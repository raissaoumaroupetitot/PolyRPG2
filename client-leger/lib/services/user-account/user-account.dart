import 'dart:convert';
import 'package:client_leger/services/authentification/auth.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class UserAccountService {
  final AuthService authService;
  final http.Client httpClient;
  final String serverBaseUrl;

  bool _fetchInFlight = false;

  final ValueNotifier<Map<String, dynamic>?> accountDetails = ValueNotifier(
    null,
  );

  UserAccountService({
    required this.authService,
    required this.httpClient,
    required this.serverBaseUrl,
  }) {
    // Dès que l’utilisateur change côté Firebase, on (re)fetch les infos.
    authService.currentUser.addListener(() {
      final u = authService.currentUser.value;
      if (u != null) {
        fetchAccountDetails();
      } else {
        accountDetails.value = null;
      }
    });
  }

  Future<bool> isUserConnected() => authService.isUserConnected();

  Future<void> fetchAccountDetails() async {
    if (_fetchInFlight) return;
    _fetchInFlight = true;

    try {
      final token = await authService.getToken(forceRefresh: false);

      final resp = await httpClient.get(
        Uri.parse('$serverBaseUrl/api/user/infos'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        accountDetails.value = data['user'] as Map<String, dynamic>?;
      } else {
        throw Exception(
          'fetchAccountDetails failed with status ${resp.statusCode}: ${resp.body}',
        );
      }
    } catch (e) {
      rethrow;
    } finally {
      _fetchInFlight = false;
    }
  }

  Future<void> signOut() async {
    try {
      final token = await authService.getToken(forceRefresh: false);

      final resp = await httpClient.post(
        Uri.parse('$serverBaseUrl/api/user/signout'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (resp.statusCode != 200 &&
          resp.statusCode != 201 &&
          resp.statusCode != 204) {
        throw Exception(
          'Signout failed with status ${resp.statusCode}: ${resp.body}',
        );
      }

      await authService.signOut();

      SocketService.I.disconnect();
      accountDetails.value = null;
    } catch (e) {
      rethrow;
    }
  }

  // Email/password direct via Firebase (puis fetch /user/infos)
  Future<void> signIn(String email, String password) async {
    await authService.signInWithEmailAndPassword(email, password);
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String username,
    required String avatarURL,
  }) async {
    final resp = await httpClient.post(
      Uri.parse('$serverBaseUrl/api/user/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'username': username,
        'avatarURL': avatarURL,
      }),
    );

    if (resp.statusCode != 200 &&
        resp.statusCode != 201 &&
        resp.statusCode != 204) {
      try {
        final body = jsonDecode(resp.body);
        final msg = body is Map<String, dynamic>
            ? (body['message'] ?? resp.body)
            : resp.body.toString();
        throw Exception(msg);
      } catch (_) {
        throw Exception(resp.body.toString());
      }
    }

    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final token = data['token'] as String;
    await authService.signInWithCustomToken(token);
  }
}

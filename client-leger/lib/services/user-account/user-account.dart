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

  // GET /user/infos avec Authorization: Bearer <idToken>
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

  /// POST /user/signout + Firebase signOut
  Future<void> signOut() async {
    try {
      final token = await authService.getToken();
      print("👉 Envoi signout avec token: $token");
      await httpClient.post(
        Uri.parse('$serverBaseUrl/api/user/signout'),
        headers: {'Authorization': 'Bearer $token'},
      );
      print("✅ signOut envoyé au serveur avec token = $token");
      await authService.signOut();
      SocketService.I.disconnect();
      accountDetails.value = null;
    } finally {
      print("👉 Firebase signOut local fait");
    }
  }

  // Email/password direct via Firebase (puis fetch /user/infos)
  Future<void> signIn(String email, String password) async {
    print('11111111111111111');
    await authService.signInWithEmailAndPassword(email, password);
    print('SIGNED IN APRESSSSS');

    // await fetchAccountDetails();
    print('SIGNED IN APRESSSSS FETCH HH');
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

    print('POST ??');
    if (resp.statusCode != 200 && resp.statusCode != 201) {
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
    // final user = data['user'] as Map<String, dynamic>?;

    await authService.signInWithCustomToken(token);
    // await fetchAccountDetails();
    // accountDetails.value = user;
  }
}

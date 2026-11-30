import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';

class WindowsGoogleOAuthService {
  WindowsGoogleOAuthService({Dio? dio, FlutterSecureStorage? storage})
    : _dio = dio ?? Dio(),
      _storage = storage ?? const FlutterSecureStorage();

  static const _clientId = String.fromEnvironment('GOOGLE_DESKTOP_CLIENT_ID');
  static const _refreshTokenKey = 'google_analytics_refresh_token';
  static const _scopes = ['https://www.googleapis.com/auth/analytics.readonly'];
  static const _authorizationEndpoint = 'accounts.google.com';
  static const _tokenEndpoint = 'https://oauth2.googleapis.com/token';
  static const _callbackPath = '/oauth2callback';

  final Dio _dio;
  final FlutterSecureStorage _storage;

  String? _accessToken;
  DateTime? _accessTokenExpiresAt;

  Future<String?> getAccessToken({required bool allowInteractiveSignIn}) async {
    if (_clientId.isEmpty) {
      if (!allowInteractiveSignIn) return null;
      throw StateError(
        'Windows Google sign-in needs a Desktop OAuth client ID. '
        'Run the app with --dart-define=GOOGLE_DESKTOP_CLIENT_ID=<client-id>.',
      );
    }

    final existingToken = await _getExistingAccessToken();
    if (existingToken != null || !allowInteractiveSignIn) {
      return existingToken;
    }

    return _authorizeInBrowser();
  }

  Future<void> signOut() async {
    _accessToken = null;
    _accessTokenExpiresAt = null;
    await _storage.delete(key: _refreshTokenKey);
  }

  Future<String?> _getExistingAccessToken() async {
    if (_accessToken != null &&
        _accessTokenExpiresAt?.isAfter(
              DateTime.now().add(const Duration(minutes: 1)),
            ) ==
            true) {
      return _accessToken;
    }

    final refreshToken = await _storage.read(key: _refreshTokenKey);
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final response = await _postTokenRequest({
        'client_id': _clientId,
        'grant_type': 'refresh_token',
        'refresh_token': refreshToken,
      });
      return _cacheAccessToken(response);
    } on DioException catch (error) {
      final body = error.response?.data;
      if (body is Map && body['error'] == 'invalid_grant') {
        await _storage.delete(key: _refreshTokenKey);
        _accessToken = null;
        _accessTokenExpiresAt = null;
        return null;
      }
      rethrow;
    }
  }

  Future<String> _authorizeInBrowser() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final redirectUri = Uri(
      scheme: 'http',
      host: '127.0.0.1',
      port: server.port,
      path: _callbackPath,
    );
    final state = _randomUrlSafeValue();
    final verifier = _randomUrlSafeValue();
    final challenge = base64Url
        .encode(sha256.convert(utf8.encode(verifier)).bytes)
        .replaceAll('=', '');
    final callback = _waitForAuthorizationCode(server, state);

    try {
      final authorizationUri = Uri.https(
        _authorizationEndpoint,
        '/o/oauth2/v2/auth',
        {
          'client_id': _clientId,
          'redirect_uri': redirectUri.toString(),
          'response_type': 'code',
          'scope': _scopes.join(' '),
          'state': state,
          'code_challenge': challenge,
          'code_challenge_method': 'S256',
          'access_type': 'offline',
          'prompt': 'consent',
        },
      );

      final launched = await launchUrl(
        authorizationUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw StateError(
          'Could not open the system browser for Google sign-in.',
        );
      }

      final authorizationCode = await callback.timeout(
        const Duration(minutes: 3),
        onTimeout: () => throw TimeoutException(
          'Google sign-in did not finish within three minutes.',
        ),
      );
      final tokenResponse = await _postTokenRequest({
        'client_id': _clientId,
        'code': authorizationCode,
        'code_verifier': verifier,
        'grant_type': 'authorization_code',
        'redirect_uri': redirectUri.toString(),
      });
      final accessToken = _cacheAccessToken(tokenResponse);
      final refreshToken = tokenResponse['refresh_token'];

      if (refreshToken is String && refreshToken.isNotEmpty) {
        await _storage.write(key: _refreshTokenKey, value: refreshToken);
      }

      return accessToken;
    } finally {
      await server.close(force: true);
    }
  }

  Future<String> _waitForAuthorizationCode(
    HttpServer server,
    String expectedState,
  ) {
    final completer = Completer<String>();

    server.listen((request) async {
      if (completer.isCompleted) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }

      if (request.uri.path != _callbackPath) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }

      final query = request.uri.queryParameters;
      if (query['state'] != expectedState) {
        request.response.statusCode = HttpStatus.badRequest;
        await request.response.close();
        return;
      }

      final error = query['error'];
      final code = query['code'];
      request.response.headers.contentType = ContentType.html;
      final resultMessage = error == null
          ? 'Google sign-in complete'
          : 'Google sign-in was not completed';
      request.response.write('<!doctype html><html><body>');
      request.response.write('<h2>$resultMessage</h2>');
      request.response.write(
        '<p>You can close this window and return to the app.</p></body></html>',
      );
      await request.response.close();

      if (error != null) {
        completer.completeError(
          StateError('Google sign-in was cancelled or denied: $error'),
        );
      } else if (code == null || code.isEmpty) {
        completer.completeError(
          StateError('Google did not return an authorization code.'),
        );
      } else {
        completer.complete(code);
      }
    });

    return completer.future;
  }

  Future<Map<String, dynamic>> _postTokenRequest(
    Map<String, String> parameters,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      _tokenEndpoint,
      data: Uri(queryParameters: parameters).query,
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    final data = response.data;
    if (data == null) {
      throw const FormatException('Google returned an empty token response.');
    }
    return data;
  }

  String _cacheAccessToken(Map<String, dynamic> response) {
    final accessToken = response['access_token'];
    final expirySeconds = response['expires_in'];

    if (accessToken is! String || accessToken.isEmpty) {
      throw const FormatException('Google did not return an access token.');
    }
    final seconds = switch (expirySeconds) {
      final num value => value.toInt(),
      final String value => int.tryParse(value),
      _ => null,
    };
    if (seconds == null || seconds <= 0) {
      throw const FormatException(
        'Google returned an invalid access token expiry.',
      );
    }

    _accessToken = accessToken;
    _accessTokenExpiresAt = DateTime.now().add(Duration(seconds: seconds));
    return accessToken;
  }

  String _randomUrlSafeValue() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }
}

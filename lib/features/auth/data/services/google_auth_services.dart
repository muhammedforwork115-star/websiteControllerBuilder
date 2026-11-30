import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:website_controller/features/auth/data/services/windows_google_oauth_service.dart';

class GoogleAuthService {
  final _googleSignIn = GoogleSignIn.instance;
  final _windowsOAuthService = WindowsGoogleOAuthService();

  bool get _isWindows =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  // Configuration
  static const clientId =
      '769329605517-oejj5pi651mg2odj4ceislbcivm2356p.apps.googleusercontent.com';

  static const webClientId =
      '769329605517-nqs6tko4de9msl8oe0d9u7h0mb2mj6ih.apps.googleusercontent.com';

  static const scopes = ['https://www.googleapis.com/auth/analytics.readonly'];

  // State
  GoogleSignInAccount? _account;
  Future<void>? _initialization;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _subscription;
  bool _isInitialized = false;

  GoogleSignInAccount? get currentAccount => _account;

  // Initialization
  Future<void> initialize() async {
    if (_isWindows) return;
    await _ensureInitialized();
    await _restoreAccount();
  }

  Future<void> deleteUser() async {
    if (_isWindows) {
      await _windowsOAuthService.signOut();
      return;
    }
    _googleSignIn.disconnect();
  }

  Future<void> _ensureInitialized() async {
    final initialization = _initialization ??= _setupGoogleSignIn();
    try {
      await initialization;
    } catch (_) {
      if (identical(_initialization, initialization)) {
        _initialization = null;
        _isInitialized = false;
      }
      rethrow;
    }
  }

  Future<void> _setupGoogleSignIn() async {
    await _googleSignIn.initialize(
      clientId: kIsWeb ? webClientId : clientId,
      serverClientId: kIsWeb ? null : webClientId,
    );
    _isInitialized = true;

    _subscription = _googleSignIn.authenticationEvents.listen((event) {
      switch (event) {
        case GoogleSignInAuthenticationEventSignIn():
          _account = event.user;

        case GoogleSignInAuthenticationEventSignOut():
          _account = null;
      }
    });
  }

  // Restore previous session
  Future<GoogleSignInAccount?> _restoreAccount() async {
    if (_account != null) return _account;

    try {
      final attempt = _googleSignIn.attemptLightweightAuthentication();

      if (attempt != null) {
        _account = await attempt;
      }
    } catch (error) {
      debugPrint('[GoogleAuth] Restore error: $error');
    }

    return _account;
  }

  Future<bool> tryAutoSignIn() async {
    if (_isWindows) {
      return await _windowsOAuthService.getAccessToken(
            allowInteractiveSignIn: false,
          ) !=
          null;
    }

    await initialize();
    return _account != null;
  }

  // Interactive sign-in
  Future<GoogleSignInAccount?> signIn() async {
    if (_isWindows) {
      throw UnsupportedError(
        'Windows Google sign-in is performed when requesting Analytics access.',
      );
    }

    await _ensureInitialized();

    if (_account != null) return _account;

    if (!_googleSignIn.supportsAuthenticate()) {
      throw UnsupportedError(
        'Interactive authentication is not supported on this platform.',
      );
    }

    try {
      _account = await _googleSignIn.authenticate();
      return _account;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    if (_isWindows) {
      await _windowsOAuthService.signOut();
      return;
    }

    await _ensureInitialized();
    await _googleSignIn.signOut();
    _account = null;
  }

  // Analytics access token
  Future<String?> getAccessToken({bool allowInteractiveSignIn = false}) {
    if (_isWindows) {
      return _windowsOAuthService.getAccessToken(
        allowInteractiveSignIn: allowInteractiveSignIn,
      );
    }

    if (kIsWeb && allowInteractiveSignIn && _isInitialized) {
      return _googleSignIn.authorizationClient
          .authorizeScopes(scopes)
          .then((authorization) => authorization.accessToken);
    }

    return _getAccessToken(allowInteractiveSignIn: allowInteractiveSignIn);
  }

  Future<String?> _getAccessToken({
    required bool allowInteractiveSignIn,
  }) async {
    await _ensureInitialized();

    var account = _account ?? await _restoreAccount();

    if (account == null && allowInteractiveSignIn) {
      if (kIsWeb) {
        final authorization = await _googleSignIn.authorizationClient
            .authorizeScopes(scopes);
        return authorization.accessToken;
      }

      account = await signIn();
    }

    if (account == null) return null;

    try {
      var authorization = await account.authorizationClient
          .authorizationForScopes(scopes);

      if (authorization == null && allowInteractiveSignIn) {
        authorization = await account.authorizationClient.authorizeScopes(
          scopes,
        );
      }

      return authorization?.accessToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      rethrow;
    }
  }

  // Cleanup
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}

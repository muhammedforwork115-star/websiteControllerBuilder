import 'package:flutter_test/flutter_test.dart';
import 'package:website_controller/features/auth/data/services/windows_google_oauth_service.dart';

void main() {
  test('interactive sign-in explains the missing Desktop OAuth client ID', () {
    final service = WindowsGoogleOAuthService();

    expect(
      service.getAccessToken(allowInteractiveSignIn: true),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('GOOGLE_DESKTOP_CLIENT_ID'),
        ),
      ),
    );
  });
}

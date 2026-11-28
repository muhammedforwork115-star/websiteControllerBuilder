abstract class GoogleAuthState {
  const GoogleAuthState();
}

class GoogleAuthInitial extends GoogleAuthState {
  const GoogleAuthInitial();
}

class GoogleAuthLoading extends GoogleAuthState {
  const GoogleAuthLoading();
}

class GoogleAuthAuthenticated extends GoogleAuthState {
  const GoogleAuthAuthenticated();
}

class GoogleAuthUnauthenticated extends GoogleAuthState {
  const GoogleAuthUnauthenticated();
}

class GoogleAuthError extends GoogleAuthState {
  const GoogleAuthError(this.message);

  final String message;
}

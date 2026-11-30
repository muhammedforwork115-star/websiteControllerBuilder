import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/features/auth/repo/auth_repo_imp.dart';

import 'google_auth_state.dart';

class GoogleAuthCubit extends Cubit<GoogleAuthState> {
  GoogleAuthCubit(this._authRepoImp) : super(const GoogleAuthInitial());

  final AuthRepoImp _authRepoImp;

  // Restore previous Google session without opening sign-in UI.
  Future<bool> autoSignIn() async {
    emit(const GoogleAuthLoading());

    try {
      final isSignedIn = await _authRepoImp.tryAutoSignIn().timeout(
        const Duration(seconds: 8),
        onTimeout: () => false,
      );

      if (isSignedIn) {
        emit(const GoogleAuthAuthenticated());
      } else {
        emit(const GoogleAuthUnauthenticated());
      }

      return isSignedIn;
    } catch (error) {
      emit(GoogleAuthError(error.toString()));
      return false;
    }
  }

  // Interactive Google sign-in.
  Future<bool> signIn() async {
    emit(const GoogleAuthLoading());

    final result = await _authRepoImp.signIn();
    return result.fold(
      (failure) {
        emit(GoogleAuthError(failure.errMessage));
        return false;
      },
      (account) {
        if (account == null) {
          emit(const GoogleAuthUnauthenticated());
          return false;
        }

        emit(const GoogleAuthAuthenticated());
        return true;
      },
    );
  }

  Future<void> signOut() async {
    try {
      await _authRepoImp.signOut();
      emit(const GoogleAuthUnauthenticated());
    } catch (error) {
      emit(GoogleAuthError(error.toString()));
    }
  }
}

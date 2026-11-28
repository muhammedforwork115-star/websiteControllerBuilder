import 'package:dartz/dartz.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:website_controller/core/failure/failure.dart';

abstract class AuthRepo {
  // Initialize Google Sign-in.
  Future<void> initialize();
  // Auto sign-in without opening the sign-in screen.
  Future<bool> tryAutoSignIn();
  // Interactive sign-in.
  Future<Either<Failure, GoogleSignInAccount?>> signIn();
  // Sign out.
  Future<void> signOut();
}

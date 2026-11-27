import 'package:dartz/dartz.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:website_controller/core/failure/failure.dart';
import 'package:website_controller/core/endpoints.dart';
import 'package:website_controller/features/auth/data/models/user_model.dart';
import 'package:website_controller/features/auth/data/services/firestore_services.dart';
import 'package:website_controller/features/auth/data/services/google_auth_services.dart';
import 'package:website_controller/features/auth/repo/auth_repo.dart';

class AuthRepoImp extends AuthRepo {
  AuthRepoImp({
    required this._googleAuthService,
    required this._firestoreServices,
  });

  final GoogleAuthService _googleAuthService;
  final FirestoreServices _firestoreServices;

  @override
  Future<void> initialize() async {
    await _googleAuthService.initialize();
  }

  @override
  Future<Either<Failure, GoogleSignInAccount?>> signIn() async {
    try {
      final user = await _googleAuthService.signIn();
      if (user == null) return const Right(null);

      final displayName = user.displayName?.trim();
      try {
        await _firestoreServices.addData(
          path: Endpoints.users,
          data: UserModel(
            userName: displayName == null || displayName.isEmpty
                ? user.email
                : displayName,
            email: user.email,
            uid: user.id,
          ),
        );
      } on Exception catch (error) {
        try {
          await _firestoreServices.deleteData(
            path: Endpoints.users,
            uid: user.id,
          );
        } on Exception catch (cleanupError) {
          return Left(
            Failure(
              errMessage:
                  '${error.toString()}\n'
                  'Additionally, user data cleanup failed: $cleanupError',
            ),
          );
        }
        return Left(Failure(errMessage: error.toString()));
      }

      return Right(user);
    } on Exception catch (error) {
      return Left(Failure(errMessage: error.toString()));
    }
  }

  @override
  Future<void> signOut() async {
    await _googleAuthService.signOut();
  }

  @override
  Future<bool> tryAutoSignIn() async {
    return await _googleAuthService.tryAutoSignIn();
  }
}

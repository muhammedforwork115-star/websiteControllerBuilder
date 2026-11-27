import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Failure {
  final String errMessage;

  Failure({required this.errMessage});
}

class SupabaseFailure extends Failure {
  SupabaseFailure({required super.errMessage});

  factory SupabaseFailure.fromPostgrest(PostgrestException exception) {
    switch (exception.code) {
      case '42P01':
        return SupabaseFailure(
          errMessage: "The requested table does not exist.",
        );

      case '23505':
        return SupabaseFailure(errMessage: "This record already exists.");

      case 'P0001':
        return SupabaseFailure(errMessage: exception.message);

      default:
        return SupabaseFailure(errMessage: exception.message);
    }
  }
}

class WearOsFailure extends Failure {
  WearOsFailure({required super.errMessage});

  factory WearOsFailure.fromPlatformException(PlatformException exception) {
    switch (exception.code) {
      case 'NO_WATCH':
        return WearOsFailure(errMessage: 'No Wear OS device is connected.');

      case 'INVALID_DATA':
        return WearOsFailure(errMessage: 'Invalid data sent to Wear OS.');

      case 'API_UNAVAILABLE':
        return WearOsFailure(
          errMessage: 'No Wear OS watch paired. Please install the Wear OS app and pair your watch first.',
        );

      case 'SEND_ERROR':
        return WearOsFailure(
          errMessage: exception.message ?? 'Failed to send data to Wear OS.',
        );

      default:
        return WearOsFailure(
          errMessage: exception.message ?? 'An unknown Wear OS error occurred.',
        );
    }
  }
}

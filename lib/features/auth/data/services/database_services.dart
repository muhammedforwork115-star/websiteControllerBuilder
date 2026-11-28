import 'package:website_controller/features/auth/data/models/user_model.dart';

abstract class DatabaseServices {
  Future<void> addData({required String path, required UserModel data});
  Future<void> deleteData({required String path, required String uid});
}

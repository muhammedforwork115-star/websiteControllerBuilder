import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:website_controller/features/auth/data/models/user_model.dart';
import 'package:website_controller/features/auth/data/services/database_services.dart';

class FirestoreServices implements DatabaseServices {
  final db = FirebaseFirestore.instance;

  @override
  Future<void> addData({
    required String path,
    required UserModel data,
  }) async {
    await db.collection(path).add(data.toJson());
  }

  @override
  Future<void> deleteData({required String path, required String uid}) async {
    final documents = await db
        .collection(path)
        .where('uid', isEqualTo: uid)
        .get();
    if (documents.docs.isEmpty) return;

    final batch = db.batch();
    for (final document in documents.docs) {
      batch.delete(document.reference);
    }
    await batch.commit();
  }
}

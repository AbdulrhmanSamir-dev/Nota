import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category_model.dart';

class CategoriesRepository {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Stream<List<CategoryModel>> getCategories(String userId) {
    return firestore
        .collection('users')
        .doc(userId)
        .collection('categories')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => CategoryModel.fromFirebase(doc.data(), doc.id))
                  .toList(),
        );
  }

  Future<void> addCategory(CategoryModel categoryModel, String userId) async {
    await firestore
        .collection('users')
        .doc(userId)
        .collection('categories')
        .add(categoryModel.toMap());
  }

  Future<void> updateCategory(
    String docId,
    String newName,
    String userId,
  ) async {
    await firestore
        .collection('users')
        .doc(userId)
        .collection('categories')
        .doc(docId)
        .update({'name': newName});
  }

  Future<void> deleteCategory(String docId, String userId) async {
    await firestore
        .collection('users')
        .doc(userId)
        .collection('categories')
        .doc(docId)
        .delete();
  }
}

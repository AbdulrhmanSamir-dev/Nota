import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/note_model.dart';

class FavoritesRepository{
  final FirebaseFirestore firestore =FirebaseFirestore.instance;

  Future<void> toggleFavorite(
      String userId,
      String categoryId,
      String noteId,
      bool newValue,
      ) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('categories')
        .doc(categoryId)
        .collection('notes')
        .doc(noteId)
        .update({'isFav': newValue});
  }


  Stream<List<NoteModel>> getFavoriteNotes(String userId) {
    return firestore
        .collectionGroup('notes')
        .where('isFav', isEqualTo: true)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => NoteModel.fromFirestore(doc.data(), doc.id))
          .toList(),
    );
  }
}
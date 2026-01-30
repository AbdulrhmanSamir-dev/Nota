// lib/data/repositories/notes_repository.dart
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/cloudinary_service.dart';
import '../models/note_model.dart';

class NotesRepository {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Stream<List<NoteModel>> getNotes(String categoryId, userId) {
    return firestore
        .collection('users')
        .doc(userId)
        .collection('categories')
        .doc(categoryId)
        .collection('notes')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
          snapshot.docs
              .map((doc) => NoteModel.fromFirestore(doc.data(), doc.id))
              .toList(),
    );
  }

  Future<String> addNote(
      String categoryId,
      NoteModel note,
      String userId, {
        File? imageFile,
      }) async {
    String? imageUrl = note.imageUrl;
    if (imageFile != null) {
      try {
        final uploaded = await CloudinaryService.uploadImage(imageFile);
        if(uploaded != null && uploaded.isNotEmpty){
          imageUrl=uploaded;
        }
      }  catch (e) {
        log('=============================ERROR UPLOADING IMAGE');
        rethrow;
      }
    }

    final noteWithImage = NoteModel(
      id: note.id,
      title: note.title,
      content: note.content,
      userId: note.userId,
      categoryId: note.categoryId,
      isFav: note.isFav,
      createdAt: note.createdAt,
      imageUrl: imageUrl,
      reminderAt: note.reminderAt,
      notificationId: note.notificationId,
    );

    final docRef = await firestore
        .collection('users')
        .doc(userId)
        .collection('categories')
        .doc(categoryId)
        .collection('notes')
        .add(noteWithImage.toMap());

    // NEW: use document id as source of truth, and compute notificationId from docRef.id.hashCode
    final computedNotificationId = docRef.id.hashCode;
    await docRef.update({'id': docRef.id, 'notificationId': computedNotificationId});

    return docRef.id;
  }

  Future<void> updateNotes(
      String categoryId,
      NoteModel note,
      String userId, {
        File? newImageFile,
      }) async {
    String? imageUrl = note.imageUrl;
    if (newImageFile != null) {
      imageUrl = await CloudinaryService.uploadImage(newImageFile);
    }

    final updatedNote = NoteModel(
      id: note.id,
      title: note.title,
      content: note.content,
      userId: note.userId,
      categoryId: note.categoryId,
      isFav: note.isFav,
      createdAt: note.createdAt,
      imageUrl: imageUrl,
      reminderAt: note.reminderAt,
      notificationId: note.notificationId,
    );

    await firestore
        .collection('users')
        .doc(userId)
        .collection('categories')
        .doc(categoryId)
        .collection('notes')
        .doc(note.id)
        .update(updatedNote.toMap(forUpdate: true));
  }

  Future<void> deleteNote(
      String categoryId,
      String noteId,
      String userId,
      ) async {
    await firestore
        .collection('users')
        .doc(userId)
        .collection('categories')
        .doc(categoryId)
        .collection('notes')
        .doc(noteId)
        .delete();
  }

  Future<void> deleteAllNotes(String categoryId, userId) async {
    final notesRef = firestore
        .collection('users')
        .doc(userId)
        .collection('categories')
        .doc(categoryId)
        .collection('notes');

    final querySnapshot = await notesRef.get();
    for (var doc in querySnapshot.docs) {
      await doc.reference.delete();
    }
  }
}

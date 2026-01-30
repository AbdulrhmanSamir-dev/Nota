// lib/bloc/notes_bloc/notes_bloc.dart
import 'dart:developer';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/note_model.dart';
import '../../data/repositories/notes_repository.dart';
import '../../services/local_notif_service.dart';

part 'notes_event.dart';
part 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final NotesRepository notesRepository;

  NotesBloc(this.notesRepository) : super(NotesInitialState()) {
    on<LoadNotesEvent>(_onLoadNotesEvent);
    on<AddNoteEvent>(_onAddNoteEvent);
    on<UpdateNoteEvent>(_onUpdateNoteEvent);
    on<DeleteNoteEvent>(_onDeleteNoteEvent);
    on<DeleteAllNotesEvent>(_onDeleteAllNoteEvent);
  }

  Future<void> _onLoadNotesEvent(
      LoadNotesEvent event,
      Emitter<NotesState> emit,
      ) async {
    emit(NotesLoadingState());
    try {
      final noteStream = notesRepository.getNotes(event.categoryId, event.userId);
      log(noteStream.toString());

      await emit.forEach<List<NoteModel>>(
        noteStream,
        onData: (notes) => NotesLoadedState(notes),
        onError: (error, _) {
          log('Error in notes stream: $error');
          return NotesErrorState(error.toString());
        },
      );
    } catch (e) {
      emit(NotesErrorState(e.toString()));
      log("=========================${e.toString()}");
    }
  }

  Future<void> _onAddNoteEvent(AddNoteEvent event, Emitter<NotesState> emit) async {
    try {
      final newNoteId = await notesRepository.addNote(
        event.categoryId,
        event.noteModel,
        event.userId,
        imageFile: event.imageFile,
      );

      // بعد ما ترجع الـ doc id، نحسب notification id من hashCode ونسجله في Firestore (تم في repo)
      // ونبرمج الإشعار هنا مع توفير docId في payload
      if (event.noteModel.reminderAt != null) {
        final scheduledAt = event.noteModel.reminderAt!.toDate();
        final nid = newNoteId.hashCode;

        // Defensive: cancel ثم schedule لتجنب التكرار
        await NotificationService.cancelNotificationById(nid);
        await NotificationService.scheduleNotification(
          id: nid,
          title: event.noteModel.title,
          body: event.noteModel.content,
          imageUrl: event.noteModel.imageUrl,
          scheduledTime: scheduledAt,
          docId: newNoteId, // مهم نرسل docId في الـ payload
        );
      }
    } catch (e) {
      emit(NotesErrorState(e.toString()));
    }
  }

  Future<void> _onUpdateNoteEvent(
      UpdateNoteEvent event,
      Emitter<NotesState> emit,
      ) async {
    try {
      await notesRepository.updateNotes(event.categoryId, event.noteModel, event.userId);

      // بعد التحديث: نتصرف على إشعارات حسب حالة reminderAt
      final nid = (event.noteModel.notificationId != null)
          ? event.noteModel.notificationId!
          : event.noteModel.id.hashCode;

      if (event.noteModel.reminderAt != null) {
        // cancel old and schedule new
        await NotificationService.cancelNotificationById(nid);
        await NotificationService.scheduleNotification(
          id: nid,
          title: event.noteModel.title,
          body: event.noteModel.content,
          imageUrl: event.noteModel.imageUrl,
          scheduledTime: event.noteModel.reminderAt!.toDate(),
          docId: event.noteModel.id,
        );
      } else {
        // reminder removed -> cancel the notification
        await NotificationService.cancelNotificationById(nid);
      }
    } catch (e) {
      emit(NotesErrorState(e.toString()));
    }
  }

  Future<void> _onDeleteNoteEvent(
      DeleteNoteEvent event,
      Emitter<NotesState> emit,
      ) async {
    try {
      // قبل حذف المستند - نلغي الاشعار لو موجود
      final doc = await notesRepository.firestore
          .collection('users')
          .doc(event.userId)
          .collection('categories')
          .doc(event.categoryId)
          .collection('notes')
          .doc(event.noteId)
          .get();

      if (doc.exists) {
        final data = doc.data();
        final nid = data != null && data['notificationId'] != null
            ? data['notificationId'] as int
            : event.noteId.hashCode;
        await NotificationService.cancelNotificationById(nid);
      }

      await notesRepository.deleteNote(event.categoryId, event.noteId, event.userId);
      add(LoadNotesEvent(event.categoryId, event.userId));
    } catch (e) {
      emit(NotesErrorState(e.toString()));
    }
  }

  Future<void> _onDeleteAllNoteEvent(
      DeleteAllNotesEvent event,
      Emitter<NotesState> emit,
      ) async {
    try{
      await notesRepository.deleteAllNotes(event.categoryId,event.userId);
    }catch(e){
      emit(NotesErrorState(e.toString()));
    }
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/notes_bloc/notes_bloc.dart';
import '../data/models/note_model.dart';

class NotesBlocActions {
  final BuildContext context;

  NotesBlocActions(this.context);

  void loadNotes(String categoryId, String userId) {
    context.read<NotesBloc>().add(LoadNotesEvent(categoryId, userId));
  }

  void addNote(
      String categoryId,
      NoteModel noteModel,
      String userId, {
        File? imageFile,
      }) {
    context.read<NotesBloc>().add(AddNoteEvent(categoryId, noteModel, userId, imageFile: imageFile));
  }

  void updateNotes(String categoryId, NoteModel noteModel, String userId) {
    context.read<NotesBloc>().add(UpdateNoteEvent(categoryId, noteModel, userId));
  }

  void deleteNotes(String categoryId, String noteId, String userId) {
    context.read<NotesBloc>().add(DeleteNoteEvent(categoryId, noteId, userId));
  }

  void deleteAllNotes(String categoryId, String userId) {
    context.read<NotesBloc>().add(DeleteAllNotesEvent(categoryId, userId));
  }
}

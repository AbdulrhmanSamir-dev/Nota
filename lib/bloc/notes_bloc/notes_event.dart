part of 'notes_bloc.dart';

sealed class NotesEvent extends Equatable {
  const NotesEvent();
  @override
  List<Object> get props => [];
}

class LoadNotesEvent extends NotesEvent{
  final String categoryId,userId;
  const LoadNotesEvent(this.categoryId, this.userId);
  @override
  List<Object> get props => [categoryId,userId];
}

class AddNoteEvent extends NotesEvent{
  final String categoryId;
  final NoteModel noteModel;
  final String userId;
  final File? imageFile;

  const AddNoteEvent(this.categoryId, this.noteModel, this.userId, {this.imageFile});
  @override
  List<Object> get props => [categoryId,noteModel,userId];
}

class UpdateNoteEvent extends NotesEvent{
  final String categoryId,userId;
  final NoteModel noteModel;

  const UpdateNoteEvent(this.categoryId, this.noteModel, this.userId);
  @override
  List<Object> get props => [categoryId,userId,noteModel];
}

class DeleteNoteEvent extends NotesEvent{
  final String categoryId,userId;
  final String noteId;

  const DeleteNoteEvent(this.categoryId, this.noteId, this.userId);
  @override
  List<Object> get props => [categoryId,userId,noteId];
}

class DeleteAllNotesEvent extends NotesEvent{
  final String categoryId,userId;

  const DeleteAllNotesEvent(this.categoryId, this.userId);

  @override
  List<Object> get props => [userId,categoryId];

}
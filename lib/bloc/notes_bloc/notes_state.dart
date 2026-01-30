part of 'notes_bloc.dart';

sealed class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object> get props => [];
}

final class NotesInitialState extends NotesState {}

final class NotesLoadingState extends NotesState {}

final class NotesLoadedState extends NotesState {
  final List<NoteModel> notes;

  const NotesLoadedState(this.notes);

  @override
  List<Object> get props => [notes];
}

final class NotesErrorState extends NotesState {
  final String errorMsg;

  const NotesErrorState(this.errorMsg);

  @override
  List<Object> get props => [errorMsg];
}

import 'package:equatable/equatable.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/note_model.dart';
import '../../data/repositories/favorite_repository.dart';

part 'favorites_event.dart';

part 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final FavoritesRepository favoritesRepository;

  FavoritesBloc(this.favoritesRepository) : super(FavoritesInitialState()) {
    on<ToggleFavoriteEvent>(_onToggleFavorite);
    on<GetFavoriteNotesEvent>(_onGetFavoriteNotes);
  }

  Future<void> _onToggleFavorite(
    ToggleFavoriteEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      await favoritesRepository.toggleFavorite(
        event.userId,
        event.categoryId,
        event.noteId,
        event.newValue,
      );
    } catch (e) {
      emit(FavoritesErrorState(e.toString()));
    }
  }

  Future<void> _onGetFavoriteNotes(
      GetFavoriteNotesEvent event,
      Emitter<FavoritesState> emit,
      ) async {
    emit(FavoritesLoadingState());

    return emit.forEach<List<NoteModel>>(
      favoritesRepository.getFavoriteNotes(event.userId),
      onData: (favorites) => FavoritesLoadedState(favorites),
      onError: (error, _) {
        return FavoritesErrorState(error.toString());
      },
    );
  }


}

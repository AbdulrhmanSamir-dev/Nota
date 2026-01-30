part of 'favorites_bloc.dart';

sealed class FavoritesEvent extends Equatable {
  const FavoritesEvent();

  @override
  List<Object> get props => [];
}

class ToggleFavoriteEvent extends FavoritesEvent {
  final String userId, categoryId, noteId;
  final bool newValue;

  const ToggleFavoriteEvent(this.userId, this.categoryId, this.noteId, this.newValue);
  @override
  List<Object> get props => [userId, categoryId, noteId,newValue];

}

class GetFavoriteNotesEvent extends FavoritesEvent{
  final String userId;

  const GetFavoriteNotesEvent(this.userId);

  @override
  List<Object> get props => [userId];
}
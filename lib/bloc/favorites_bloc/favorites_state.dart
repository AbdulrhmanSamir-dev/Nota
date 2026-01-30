part of 'favorites_bloc.dart';

sealed class FavoritesState extends Equatable {
  const FavoritesState();

  @override
  List<Object> get props => [];
}

final class FavoritesInitialState extends FavoritesState {}

final class FavoritesLoadingState extends FavoritesState{}

final class FavoritesLoadedState extends FavoritesState{
  final List<NoteModel> favorites;

  const FavoritesLoadedState(this.favorites);

  @override
  List<Object> get props => [favorites];
}

final class FavoritesErrorState extends FavoritesState{
  final String errorMsg;

  const FavoritesErrorState(this.errorMsg);

  @override
  List<Object> get props => [errorMsg];
}

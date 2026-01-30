import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/favorites_bloc/favorites_bloc.dart';

class FavoritesBlocActions {
  final BuildContext context;

  FavoritesBlocActions(this.context);

  void toggleFavorite(String userId, categoryId, noteId, bool newValue) {
    context.read<FavoritesBloc>().add(
      ToggleFavoriteEvent(userId, categoryId, noteId, newValue),
    );
  }

  void getFavoriteNotes(String userId){
    context.read<FavoritesBloc>().add(GetFavoriteNotesEvent(userId));
  }
}

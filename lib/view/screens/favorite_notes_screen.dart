import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/favorites_bloc/favorites_bloc.dart';
import '../widgets/note_widget.dart';

class FavoriteNotesScreen extends StatelessWidget {
  final String userId;

  const FavoriteNotesScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    context.read<FavoritesBloc>().add(GetFavoriteNotesEvent(userId));

    return Scaffold(
      appBar: AppBar(title:  Text(tr("favorites"))),
      body: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, state) {
          if (state is FavoritesLoadingState) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is FavoritesLoadedState) {
            if (state.favorites.isEmpty) {
              return  Center(child: Text(tr("no_favorite_notes")));
            }
            return ListView.builder(
              itemCount: state.favorites.length,
              itemBuilder: (context, index) {
                final note = state.favorites[index];
                return NoteWidget(categoryId: note.categoryId,
                    userId: userId,
                    index: index,
                    note: note,
                    newValue: note.isFav,
                    noteId: note.id);
              },
            );
          } else if (state is FavoritesErrorState) {
            return Center(child: Text('Error: ${state.errorMsg}'));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}


import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/category_model.dart';
import '../../data/repositories/categories_repository.dart';

part 'category_event.dart';

part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoriesRepository categoriesRepository;

  CategoryBloc(this.categoriesRepository) : super(CategoryInitialState()) {
    on<LoadCategoriesEvent>(_onLoadCategoriesEvent);
    on<AddCategoryEvent>(_onAddCategoryEvent);
    on<UpdateCategoryEvent>(_onUpdateCategoryEvent);
    on<DeleteCategoryEvent>(_onDeleteCategoryEvent);

  }

  Future<void> _onLoadCategoriesEvent(
      LoadCategoriesEvent event,
      Emitter<CategoryState> emit,
      ) async {
    emit(CategoryLoadingState());
    try {
      final categoryStream = categoriesRepository.getCategories(event.userId);
      await emit.forEach(
        categoryStream,
        onData: (category) => CategoryLoadedState(category),
        onError: (error, _) => CategoryErrorState(error.toString()),
      );
    } catch (e) {
      emit(CategoryErrorState(e.toString()));
    }
  }

  Future<void> _onAddCategoryEvent(AddCategoryEvent event,Emitter<CategoryState> emit)async{
    try{
      await categoriesRepository.addCategory(event.categoryModel,event.userId);
    }catch (e){
      emit(CategoryErrorState(e.toString()));
    }
  }

  Future<void>_onUpdateCategoryEvent(UpdateCategoryEvent event,Emitter<CategoryState> emit)async{
    try{
      await categoriesRepository.updateCategory(event.docID, event.newName,event.userId);
    }catch (e){
      emit(CategoryErrorState(e.toString()));
    }
  }
  Future<void> _onDeleteCategoryEvent(DeleteCategoryEvent event,Emitter<CategoryState> emit)async{
    try{
      await categoriesRepository.deleteCategory(event.docId,event.userId);
    }catch (e){
      emit(CategoryErrorState(e.toString()));
    }
  }
}


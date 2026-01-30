
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/category_bloc/category_bloc.dart';
import '../data/models/category_model.dart';

class CategoryBlocActions {
  final BuildContext context;

  CategoryBlocActions(this.context);

  void loadCategories(String userId) {
    context.read<CategoryBloc>().add(LoadCategoriesEvent(userId));
  }

  void addCategory(CategoryModel categoryModel,String userId) {
    context.read<CategoryBloc>().add(AddCategoryEvent(categoryModel,userId));
  }

  void updateCategory(String docID, newName,userId) {
    context.read<CategoryBloc>().add(UpdateCategoryEvent(docID, newName,userId));
  }

  void deleteCategory(String docId,userId) async {
    context.read<CategoryBloc>().add(DeleteCategoryEvent(docId,userId));
  }
}

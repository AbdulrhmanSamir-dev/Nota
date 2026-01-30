part of 'category_bloc.dart';

sealed class CategoryEvent extends Equatable {
  const CategoryEvent();
  @override
  List<Object> get props => [];
}

class LoadCategoriesEvent extends CategoryEvent{
  final String userId;

  const LoadCategoriesEvent(this.userId);
  @override
  List<Object> get props => [userId];
}

class AddCategoryEvent extends CategoryEvent{
  final CategoryModel categoryModel;
  final String userId;

  const AddCategoryEvent(this.categoryModel, this.userId);
  @override
  List<Object> get props => [categoryModel,userId];
}

class UpdateCategoryEvent extends CategoryEvent{
  final String docID,newName,userId;

  const UpdateCategoryEvent( this.docID, this.newName, this.userId);
  @override
  List<Object> get props => [docID,newName,userId];
}

class DeleteCategoryEvent extends CategoryEvent{
  final String docId,userId;

  const DeleteCategoryEvent(this.docId, this.userId);
  @override
  List<Object> get props => [docId,userId];
}

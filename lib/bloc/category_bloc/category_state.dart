part of 'category_bloc.dart';

sealed class CategoryState extends Equatable {
  const CategoryState();

  @override
  List<Object> get props => [];
}

final class CategoryInitialState extends CategoryState {}
final class CategoryLoadingState extends CategoryState {}
final class CategoryLoadedState extends CategoryState {
  final List<CategoryModel> categoryModel;

  const CategoryLoadedState(this.categoryModel);
  @override
  List<Object> get props => [categoryModel];

}
final class CategoryErrorState extends CategoryState {
  final String errorMsg;

  const CategoryErrorState(this.errorMsg);
  @override
  List<Object> get props => [errorMsg];
}

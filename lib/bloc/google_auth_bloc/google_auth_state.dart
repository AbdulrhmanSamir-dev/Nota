part of 'google_auth_bloc.dart';

sealed class GoogleAuthState extends Equatable {
  const GoogleAuthState();

  @override
  List<Object> get props => [];
}

class GoogleAuthInitialState extends GoogleAuthState {}

class GoogleAuthLoadingState extends GoogleAuthState {}

class GoogleAuthSuccessState extends GoogleAuthState {
  final User user;

  const GoogleAuthSuccessState(this.user);
  @override
  List<Object> get props => [user.uid];
}

class GoogleAuthErrorState extends GoogleAuthState {
  final String errorMessage;

  const GoogleAuthErrorState(this.errorMessage);
  @override
  List<Object> get props => [errorMessage];
}

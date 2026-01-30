import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/google_auth_service.dart';

part 'google_auth_event.dart';

part 'google_auth_state.dart';

class GoogleAuthBloc extends Bloc<GoogleAuthEvent, GoogleAuthState> {
  final GoogleAuth _googleAuth;

  GoogleAuthBloc({required GoogleAuth googleAuth})
    : _googleAuth = googleAuth,
      super(GoogleAuthInitialState()) {
    on<GoogleAuthRequested>(_onGoogleAuthRequested);
  }

  Future<void> _onGoogleAuthRequested(
    GoogleAuthRequested event,
    Emitter<GoogleAuthState> emit,
  ) async {
    emit(GoogleAuthLoadingState());
    try{
      final UserCredential? userCred = await _googleAuth.signInWithGoogle();
      if(userCred == null || userCred.user == null){
        emit(GoogleAuthErrorState("Loging-In using this user is cancelled"));
        return;
      }
      emit(GoogleAuthSuccessState(userCred.user!));
    }on FirebaseAuthException catch (e){
      emit(GoogleAuthErrorState(e.message ?? e.code));
    }on UnsupportedError catch (e){
      emit(GoogleAuthErrorState(e.message?? 'UnSupported on this app'));
    }catch (e){
      emit(GoogleAuthErrorState(e.toString()));
    }
  }
}

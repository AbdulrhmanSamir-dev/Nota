import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../data/models/user_model.dart';

class GoogleAuth {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final String webClientId =
      '904667728106-sj8dg75bfn5l17obfpj0k70jcit7vlnf.apps.googleusercontent.com';

  Future<UserCredential?> signInWithGoogle() async {
    await _googleSignIn.initialize(clientId: kIsWeb ? webClientId : null);
    if(kIsWeb && !_googleSignIn.supportsAuthenticate()){
      throw UnsupportedError('==========UnSupported Error');
    }
    final GoogleSignInAccount? account =
        await _googleSignIn.authenticate();
    if(account == null){
      return null;
    }
    final GoogleSignInAuthentication auth =
       await account.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: auth.idToken,
    );
    final userCred = await _firebaseAuth.signInWithCredential(credential);
    final user = userCred.user;
    final docRef = FirebaseFirestore.instance.collection('users').doc(user!.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set(UserModel(
        userId: user!.uid,
        userName: user.displayName ?? 'No Name',
      ).toMap());
    }
    return userCred;
  }
  Future<void> signOut()async{
    await _firebaseAuth.signOut();
    await _googleSignIn.disconnect();
  }
}

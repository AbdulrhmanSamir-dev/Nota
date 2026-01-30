import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';

import '../../data/models/user_model.dart';
import '../widgets/another_auth_way.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/heading_pic.dart';
import '../widgets/heading_title.dart';
import 'home_screen.dart';
import 'log_in_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController userName = TextEditingController();

  final TextEditingController email = TextEditingController();

  final TextEditingController password = TextEditingController();

  final TextEditingController confirmPassword = TextEditingController();

  final GlobalKey<FormState> formState = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    userName.dispose();
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Form(
              key: formState,
              child: Column(
                children: [
                  const HeadingPic(),
                  Center(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        HeadingTitle(
                          title: tr("sign_up_title"),
                          description: tr("sign_up_description"),
                        ),
                        const SizedBox(height: 20),

                        /// User Name
                        CustomTextField(
                          controller: userName,
                          title: tr("username"),
                          hintText: tr("username_hint"),
                        ),
                        const SizedBox(height: 10),

                        /// Email
                        CustomTextField(
                          controller: email,
                          title: tr("email"),
                          hintText: tr("email_hint"),
                        ),
                        const SizedBox(height: 10),

                        /// Password
                        CustomTextField(
                          controller: password,
                          title: tr("password"),
                          hintText: tr("password_hint"),
                          suffixIcon: true,
                          obsecureText: true,
                        ),
                        const SizedBox(height: 10),

                        /// Confirm Password
                        CustomTextField(
                          controller: confirmPassword,
                          title: tr("confirm_password"),
                          hintText: tr("confirm_password_hint"),
                          suffixIcon: true,
                          obsecureText: true,
                        ),
                        const SizedBox(height: 20),

                        /// Sign Up Button
                        isLoading
                            ? const CircularProgressIndicator.adaptive()
                            : CustomButton(
                              title: tr("sign_up_button"),
                              onPressed: () async {
                                isLoading = true;
                                setState(() {});

                                if (formState.currentState!.validate()) {
                                  if (password.text != confirmPassword.text) {
                                    AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.error,
                                      title: tr("error_title"),
                                      desc: tr("password_not_match"),
                                      btnOkOnPress: () {},
                                    ).show();
                                    return;
                                  }

                                  try {
                                    final credential = await FirebaseAuth
                                        .instance
                                        .createUserWithEmailAndPassword(
                                          email: email.text.trim(),
                                          password: password.text.trim(),
                                        );
                                    final uid = credential.user!.uid;
                                    await FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(uid)
                                        .set(
                                          UserModel(
                                            userId: uid,
                                            userName: userName.text.trim(),
                                          ).toMap(),
                                        );

                                    await credential.user!.updateDisplayName(
                                      userName.text.trim(),
                                    );

                                    if (FirebaseAuth
                                        .instance
                                        .currentUser!
                                        .emailVerified) {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const HomeScreen(),
                                        ),
                                      );
                                    } else {
                                      FirebaseAuth.instance.currentUser!
                                          .sendEmailVerification();
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const LogInScreen(),
                                        ),
                                      );
                                    }
                                    isLoading = false;
                                    setState(() {});
                                  } on FirebaseAuthException catch (e) {
                                    if (e.code == 'weak-password') {
                                      AwesomeDialog(
                                        context: context,
                                        dialogType: DialogType.error,
                                        animType: AnimType.bottomSlide,
                                        title: tr("error_title"),
                                        desc:
                                            tr("weak_password_error"),
                                        btnCancelOnPress: () {},
                                        btnOkOnPress: () {},
                                      ).show();
                                    } else if (e.code ==
                                        'email-already-in-use') {
                                      AwesomeDialog(
                                        context: context,
                                        dialogType: DialogType.warning,
                                        animType: AnimType.scale,
                                        title: tr("error_title"),
                                        desc:
                                            tr("email_already_in_use_error"),
                                        btnCancelOnPress: () {},
                                        btnOkOnPress: () {},
                                      ).show();
                                    } else if (e.code == 'invalid-email') {
                                      AwesomeDialog(
                                        context: context,
                                        dialogType: DialogType.error,
                                        title: tr("error_title"),
                                        desc: tr("invalid_email_error"),
                                        btnOkOnPress: () {},
                                      ).show();
                                    }
                                  } catch (e) {
                                    print("Error: $e");
                                  }
                                } else {
                                  print('=============SignUp failed');
                                }
                              },
                            ),
                        const SizedBox(height: 20),

                        AnotherAuthWay(
                          haveAccountOrNot: tr("already_have_account"),
                          authWay: tr("log_in"),
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

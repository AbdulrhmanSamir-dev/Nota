import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nota/view/screens/sign_up_screen.dart';

import '../../bloc/google_auth_bloc/google_auth_bloc.dart';
import '../../data/models/user_model.dart';
import '../widgets/another_auth_way.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/heading_pic.dart';
import '../widgets/heading_title.dart';
import 'home_screen.dart';

class LogInScreen extends StatefulWidget {
  const LogInScreen({super.key});

  @override
  State<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends State<LogInScreen> {
  final TextEditingController email = TextEditingController();

  final TextEditingController password = TextEditingController();

  GlobalKey<FormState> formState = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    email.dispose();
    password.dispose();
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
                  HeadingPic(),
                  BlocListener<GoogleAuthBloc, GoogleAuthState>(
                    listener: (context, state) {
                      if (state is GoogleAuthSuccessState) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => HomeScreen()),
                        );
                      } else if (state is GoogleAuthErrorState) {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.error,
                          title: 'Google Sign-In failed',
                          desc: state.errorMessage,
                          btnOkOnPress: () {},
                        ).show();
                      }
                    },
                    child: Center(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          HeadingTitle(
                            title: tr("login_title"),
                            description: tr("login_description"),
                          ),
                          const SizedBox(height: 20),
                          CustomTextField(
                            controller: email,
                            title: tr("email"),
                            hintText: tr("email_hint"),
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            controller: password,
                            title: tr("password"),
                            hintText: tr("password_hint"),
                            suffixIcon: true,
                            obsecureText: true,
                          ),
                          // -------- Forgot Password ----------
                          Container(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () async {
                                if (email.text.isEmpty) {
                                  AwesomeDialog(
                                    context: context,
                                    dialogType: DialogType.error,
                                    title: tr("error_title"),
                                    desc: tr("invalid_data"),
                                    btnOkOnPress: () {},
                                  ).show();
                                  return;
                                }

                                try {
                                  await FirebaseAuth.instance
                                      .sendPasswordResetEmail(
                                        email: email.text.trim(),
                                      );

                                  AwesomeDialog(
                                    context: context,
                                    dialogType: DialogType.info,
                                    title: tr("check_email_title"),
                                    desc:
                                       tr("check_email_desc"),
                                    btnOkOnPress: () {},
                                  ).show();
                                } on FirebaseAuthException catch (e) {
                                  if (e.code == 'invalid-email') {
                                    AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.error,
                                      title: tr("error_title"),
                                      desc: tr("invalid_email_error"),
                                      btnOkOnPress: () {},
                                    ).show();
                                  } else if (e.code == 'user-not-found') {
                                    AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.error,
                                      title: tr("error_title"),
                                      desc:
                                          tr("user_not_found_error"),
                                      btnOkOnPress: () {},
                                    ).show();
                                  } else {
                                    AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.error,
                                      title: tr("error_title"),
                                      desc:
                                          e.message ?? tr("something_went_wrong"),
                                      btnOkOnPress: () {},
                                    ).show();
                                  }
                                }
                              },
                              child:  Text(
                                tr("forgot_password"),
                                style: TextStyle(color: Colors.black54),
                              ),
                            ),
                          ),
                          // -------- Login Button ----------
                          isLoading
                              ? CircularProgressIndicator.adaptive()
                              : CustomButton(
                                title: tr("login_button"),
                                onPressed: () async {
                                  if (formState.currentState!.validate()) {
                                    try {
                                      isLoading = true;
                                      setState(() {});
                                      await FirebaseAuth.instance
                                          .signInWithEmailAndPassword(
                                            email: email.text.trim(),
                                            password: password.text.trim(),
                                          );
                                      final uid =
                                          FirebaseAuth
                                              .instance
                                              .currentUser!
                                              .uid;
                                      final doc =
                                          await FirebaseFirestore.instance
                                              .collection('users')
                                              .doc(uid)
                                              .get();
                                      final user = UserModel.fromFirestore(
                                        doc.data()!,
                                        doc.id,
                                      );

                                      if (FirebaseAuth
                                          .instance
                                          .currentUser!
                                          .emailVerified) {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => HomeScreen(),
                                          ),
                                        );
                                      } else {
                                        AwesomeDialog(
                                          context: context,
                                          dialogType: DialogType.warning,
                                          title: tr("email_not_verified_warning"),
                                          desc:
                                              tr("email_not_verified_warning"),
                                          btnOkOnPress: () {},
                                        ).show();
                                      }
                                    } on FirebaseAuthException catch (e) {
                                      isLoading = false;
                                      setState(() {});
                                      if (e.code == 'invalid-email') {
                                        AwesomeDialog(
                                          context: context,
                                          dialogType: DialogType.error,
                                          title: tr("error_title"),
                                          desc: tr("invalid_email_error"),
                                          btnOkOnPress: () {},
                                        ).show();
                                      } else if (e.code == 'user-not-found') {
                                        AwesomeDialog(
                                          context: context,
                                          dialogType: DialogType.error,
                                          title: tr("error_title"),
                                          desc:
                                             tr("user_not_found_error"),
                                          btnOkOnPress: () {},
                                        ).show();
                                      } else if (e.code == 'wrong-password') {
                                        AwesomeDialog(
                                          context: context,
                                          dialogType: DialogType.error,
                                          title: tr("error_title"),
                                          desc:
                                              tr("wrong_password_error"),
                                          btnOkOnPress: () {},
                                        ).show();
                                      } else {
                                        AwesomeDialog(
                                          context: context,
                                          dialogType: DialogType.error,
                                          title: tr("error_title"),
                                          desc:
                                              e.message ??
                                              tr("something_went_wrong"),
                                          btnOkOnPress: () {},
                                        ).show();
                                      }
                                    }
                                  } else {
                                    print('LogIn Failed');
                                  }
                                },
                              ),
                          const SizedBox(height: 20),
                          // -------- Divider ----------
                          Container(
                            width: double.infinity,
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                                 Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text(
                                    tr("or_login_with_google"),
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // -------- Google Login ----------
                          BlocBuilder<GoogleAuthBloc, GoogleAuthState>(
                            builder: (context, state) {
                              final loading = state is GoogleAuthLoadingState;
                              return MaterialButton(
                                onPressed:
                                    loading
                                        ? null
                                        : () {
                                          context.read<GoogleAuthBloc>().add(
                                            GoogleAuthRequested(),
                                          );

                                        },
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                height: 55,
                                child:
                                    loading
                                        ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                        : Image.asset(
                                          'assets/images/googleIcon.png',
                                          width: 50,
                                          height: 50,
                                        ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          // -------- Go to SignUp ----------
                          AnotherAuthWay(
                            haveAccountOrNot: tr("dont_have_account"),
                            authWay: tr("register"),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SignUpScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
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

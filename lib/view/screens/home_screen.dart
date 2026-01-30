import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/category_bloc/category_bloc.dart';
import '../../bloc/theme/theme_bloc.dart';
import '../../data/models/category_model.dart';
import '../../services/category_bloc_actions.dart';
import '../../services/google_auth_service.dart';
import '../../services/local_notif_service.dart';
import '../widgets/category_item_widget.dart';
import '../widgets/custom_text_field.dart';
import 'favorite_notes_screen.dart';
import 'log_in_screen.dart';
import 'notification_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GlobalKey<FormState> formState = GlobalKey<FormState>();

  TextEditingController name = TextEditingController();

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    name.dispose();
  }

  @override
  void initState() {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    context.read<CategoryBloc>().add(LoadCategoriesEvent(userId));

    super.initState();
    // NotificationService.scheduleDailyReminder();

  }

  List<QueryDocumentSnapshot> data = [];

  @override
  Widget build(BuildContext context) {
    final categoryActions = CategoryBlocActions(context);
    double screenHeight = MediaQuery.sizeOf(context).height;
    return SafeArea(
      child: Scaffold(
        drawer: Drawer(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                accountName: Text(
                  FirebaseAuth.instance.currentUser?.displayName ?? "No Name",
                ),
                accountEmail: Text(
                  FirebaseAuth.instance.currentUser?.email ?? "No Email",
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Image.network(
                    FirebaseAuth.instance.currentUser!.photoURL.toString(),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.language),
                title:
                context.locale.languageCode == 'ar'
                    ? Text('English')
                    : Text('Arabic'),
                onTap: ()async {
                  final currentLocale = context.locale;
                  if (currentLocale.languageCode == 'ar') {
                    context.setLocale(Locale('en'));
                  } else {
                    context.setLocale(Locale('ar'));
                  }
                  await NotificationService.cancelDailyNotification();
                  await NotificationService.scheduleDailyReminder();

                },
              ),
              ListTile(
                leading: const Icon(Icons.notifications),
                title: Text(tr("not_settings")),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
                  );
                },
              ),

              ListTile(
                leading: Icon(Icons.exit_to_app, color: Colors.red),
                title: Text(tr("logout")),
                onTap: () {
                  AwesomeDialog(
                    context: context,
                    dialogType: DialogType.warning,
                    title: tr("logging_out_title"),
                    desc: tr("logging_out_desc"),
                    btnCancelOnPress: () {},
                    btnOkOnPress: () async {
                      await GoogleAuth().signOut();
                      if (context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => LogInScreen()),
                        );
                      }
                    },
                  ).show();
                },
              ),
      
            ],
          ),
        ),
      
        floatingActionButton: FloatingActionButton(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.only(
              topLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          splashColor: Colors.orange,
          backgroundColor: Colors.lime,
          child: Icon(Icons.add, color: Colors.lime.shade900),
          onPressed: () {
            name.clear();
            showModalBottomSheet(
              isScrollControlled: true,
              useSafeArea: true,
              showDragHandle: true,
              context: context,
              builder: (context) {
                return Padding(
                  padding: EdgeInsets.only(
                    top: 12.0,
                    right: 8,
                    left: 8,
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Form(
                    key: formState,
                    child: SizedBox(
                      height: screenHeight * .4,
                      child: Column(
                        children: [
                          CustomTextField(
                            controller: name,
                            title: tr("category_name"),
                            hintText: tr("category_name_hint"),
                          ),
                          SizedBox(height: 10),
                          MaterialButton(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            onPressed: () {
                              if (name.text == '') {
                                AwesomeDialog(
                                  context: context,
                                  dialogType: DialogType.warning,
                                  title: tr("category_name_empty"),
                                  desc: tr("category_name_empty"),
                                  btnOkOnPress: () {},
                                ).show();
                                return;
                              }
                              final userId =
                                  FirebaseAuth.instance.currentUser!.uid;
      
                              categoryActions.addCategory(
                                CategoryModel(
                                  id: '',
                                  name: name.text,
                                  userId: userId,
                                ),
                                userId,
                              );
                              Navigator.pop(context);
                            },
                            color: Colors.lime,
                            child: Text(
                              tr("add"),
                              style: TextStyle(color: Colors.blue),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
        appBar: AppBar(
          title: Text(tr('home_appBar')),
          actions: <Widget>[
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => FavoriteNotesScreen(
                          userId: FirebaseAuth.instance.currentUser!.uid,
                        ),
                  ),
                );
              },
              icon: Icon(Icons.favorite, color: Colors.red),
            ),
            BlocBuilder<ThemeBloc, ThemeState>(
              builder: (context, state) {
                return IconButton(
                  onPressed: () {
                    context.read<ThemeBloc>().add(ToggleThemeEvent());
                  },
                  icon:
                  state is LightThemeState
                      ? Icon(Icons.dark_mode)
                      : Icon(Icons.light_mode,color: Colors.white,),
                );
              },
            ),
      
          ],
        ),
        body: BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, state) {
            if (state is CategoryLoadingState) {
              return Center(child: CircularProgressIndicator.adaptive());
            } else if (state is CategoryLoadedState) {
              final docs = state.categoryModel;
              return docs.isEmpty
                  ? Center(child: Text(tr("no_categories_found")))
                  : GridView.builder(
                    itemCount: docs.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                    ),
                    itemBuilder: (context, i) {
                      return CategoryItemWidget(
                        docId: docs[i].id,
                        oldName: docs[i].name,
                        userId: docs[i].userId,
                        createdAt: docs[i].createdAt,
                      );
                    },
                  );
            } else if (state is CategoryErrorState) {
              log(state.errorMsg);
              return Center(child: Text('Error: ${state.errorMsg}'));
            }
            return SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

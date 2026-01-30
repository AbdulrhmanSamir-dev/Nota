import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nota/services/google_auth_service.dart';
import 'package:nota/services/local_notif_service.dart';
import 'package:nota/view/screens/home_screen.dart';
import 'package:nota/view/screens/log_in_screen.dart';

import 'bloc/category_bloc/category_bloc.dart';
import 'bloc/favorites_bloc/favorites_bloc.dart';
import 'bloc/google_auth_bloc/google_auth_bloc.dart';
import 'bloc/notes_bloc/notes_bloc.dart';
import 'bloc/theme/theme_bloc.dart';
import 'data/repositories/categories_repository.dart';
import 'data/repositories/favorite_repository.dart';
import 'data/repositories/notes_repository.dart';
import 'data/theme/theme_data.dart';
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService.initialize();
  await NotificationService.scheduleDailyReminder();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('ar'),
      child: const FireBaseTraining(),
    ),
  );

  await NotificationService.scheduleDailyReminder();

  // Future.delayed(const Duration(seconds: 1), () async {
  //   await NotificationService.initialize();
  //   await NotificationService.scheduleDailyReminder();
  // });
}

class FireBaseTraining extends StatefulWidget {
  const FireBaseTraining({super.key});

  @override
  State<FireBaseTraining> createState() => _FireBaseTrainingState();
}

class _FireBaseTrainingState extends State<FireBaseTraining> {

  @override
  void initState() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        print('====================User is currently signed out!');
      } else {
        print('========================User is signed in!');
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => GoogleAuthBloc(googleAuth: GoogleAuth())),
        BlocProvider(create: (_) => NotesBloc(NotesRepository())),
        BlocProvider(create: (_) => CategoryBloc(CategoriesRepository())),
        BlocProvider(create: (_) => FavoritesBloc(FavoritesRepository())),
        BlocProvider(create: (_) => ThemeBloc()..add(LoadThemeEvent())),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            theme:
                state is LightThemeState
                    ? MyThemeDate.lightTheme
                    : MyThemeDate.darkTheme,
            debugShowCheckedModeBanner: false,
            home:
                (FirebaseAuth.instance.currentUser == null ||
                        !FirebaseAuth.instance.currentUser!.emailVerified)
                    ? LogInScreen()
                    : HomeScreen(),
          );
        },
      ),
    );
  }
}

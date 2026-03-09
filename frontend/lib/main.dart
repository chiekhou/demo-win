import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'app_router.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/favorites/presentation/bloc/favorite_bloc.dart';
import 'features/search/presentation/bloc/search_bloc.dart';
import 'features/reviews/presentation/bloc/review_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  runApp(const WinApp());
}

class WinApp extends StatelessWidget {
  const WinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Auth BLoC - Global
        BlocProvider(
          create: (_) => AuthBloc()..add(AuthCheckRequested()),
        ),
        // Home BLoC - Global
        BlocProvider(
          create: (_) => HomeBloc()..add(HomeLoadData()),
        ),
        // Favorites BLoC - Global
        BlocProvider(
          create: (_) => FavoriteBloc(),
        ),
        // Search BLoC - Global
        BlocProvider(
          create: (_) => SearchBloc(),
        ),
        // Review BLoC - Global
        BlocProvider(
          create: (_) => ReviewBloc(),
        ),
      ],
      child: MaterialApp.router(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        routerConfig: AppRouter.router,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.0),
            ),
            child: child!,
          );
        },
      ),
    );
  }
}

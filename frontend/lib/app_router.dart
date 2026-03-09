import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/register_page.dart';
import 'features/auth/presentation/pages/forgot_password_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/home/presentation/pages/main_page.dart';
import 'features/search/presentation/pages/search_page.dart';
import 'features/establishment/presentation/pages/establishment_details_page.dart';
import 'features/favorites/presentation/pages/favorites_page.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'features/reviews/presentation/pages/write_review_page.dart';
import 'features/home/presentation/pages/category_page.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String main = '/main';
  static const String home = '/home';
  static const String search = '/search';
  static const String favorites = '/favorites';
  static const String profile = '/profile';
  static const String establishment = '/establishment/:id';
  static const String establishmentBySlug = '/e/:slug';
  static const String category = '/category/:id';
  static const String writeReview = '/review/:establishmentId';
  static const String editProfile = '/profile/edit';
  static const String settings = '/settings';
  static const String myReviews = '/my-reviews';
  
  // Partner routes
  static const String partnerDashboard = '/partner';
  static const String partnerEstablishments = '/partner/establishments';
  static const String partnerAddEstablishment = '/partner/establishments/add';
  static const String partnerEditEstablishment = '/partner/establishments/:id/edit';
}

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.main,
    debugLogDiagnostics: true,
    routes: [
      // Auth Routes
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordPage(),
      ),

      // Main Shell Route with Bottom Navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainPage(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.main,
            name: 'main',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomePage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.search,
            name: 'search',
            pageBuilder: (context, state) {
              final query = state.uri.queryParameters['q'];
              final categoryId = state.uri.queryParameters['category'];
              final wilayaId = state.uri.queryParameters['wilaya'];
              return NoTransitionPage(
                child: SearchPage(
                  initialQuery: query,
                  categoryId: categoryId,
                  wilayaId: wilayaId,
                ),
              );
            },
          ),
          GoRoute(
            path: AppRoutes.favorites,
            name: 'favorites',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FavoritesPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            name: 'profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfilePage(),
            ),
          ),
        ],
      ),

      // Establishment Details
      GoRoute(
        path: AppRoutes.establishment,
        name: 'establishment',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return EstablishmentDetailsPage(establishmentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.establishmentBySlug,
        name: 'establishmentBySlug',
        builder: (context, state) {
          final slug = state.pathParameters['slug']!;
          return EstablishmentDetailsPage(slug: slug);
        },
      ),

      // Category
      GoRoute(
        path: AppRoutes.category,
        name: 'category',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final name = state.uri.queryParameters['name'];
          return CategoryPage(categoryId: id, categoryName: name);
        },
      ),

      // Write Review
      GoRoute(
        path: AppRoutes.writeReview,
        name: 'writeReview',
        builder: (context, state) {
          final establishmentId = state.pathParameters['establishmentId']!;
          final establishmentName = state.uri.queryParameters['name'];
          return WriteReviewPage(
            establishmentId: establishmentId,
            establishmentName: establishmentName,
          );
        },
      ),
    ],

    // Error Page
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page non trouvée',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(state.uri.toString()),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.main),
              child: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    ),
  );
}

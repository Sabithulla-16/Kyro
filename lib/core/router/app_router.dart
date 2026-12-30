import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/chat/presentation/chat_history_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/discovery/presentation/explore_models_screen.dart';
import '../../features/discovery/presentation/model_details_screen.dart';
import '../../features/discovery/presentation/search_filters_screen.dart';
import '../../features/downloads/presentation/downloads_manager_screen.dart';
import '../../features/models/presentation/model_selection_screen.dart';
import '../../features/models/presentation/my_models_screen.dart';
import '../../features/onboarding/presentation/device_compatibility_screen.dart';
import '../../features/onboarding/presentation/initial_setup_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/performance/presentation/device_performance_screen.dart';
import '../../features/settings/presentation/about_privacy_screen.dart';
import '../../features/settings/presentation/diagnostics_screen.dart';
import '../../features/settings/presentation/general_settings_screen.dart';
import '../../features/settings/presentation/inference_settings_screen.dart';
import '../../features/settings/presentation/licences_screen.dart';
import '../../features/storage/presentation/storage_management_screen.dart';
import '../../features/vision/presentation/image_understanding_screen.dart';
import '../widgets/app_shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/compatibility',
        builder: (context, state) => const DeviceCompatibilityScreen(),
      ),
      GoRoute(
        path: '/setup',
        builder: (context, state) => const InitialSetupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          // Tab 1: Explore (+ My Models per spec)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const ExploreModelsScreen(),
                routes: [
                  GoRoute(
                    path: 'search',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => SearchFiltersScreen(
                      initialCategory: state.uri.queryParameters['category'],
                    ),
                  ),
                  GoRoute(
                    path: 'model/:owner/:repo',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final owner = state.pathParameters['owner'] ?? '';
                      final repo = state.pathParameters['repo'] ?? '';
                      return ModelDetailsScreen(repoId: '$owner/$repo');
                    },
                  ),
                ],
              ),
              GoRoute(
                path: '/models',
                builder: (context, state) => const MyModelsScreen(),
              ),
            ],
          ),
          // Tab 2: Chat
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chat',
                builder: (context, state) => const ChatScreen(),
                routes: [
                  GoRoute(
                    path: 'history',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const ChatHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'vision',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const ImageUnderstandingScreen(),
                  ),
                  GoRoute(
                    path: 'select-model',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const ModelSelectionScreen(),
                  ),
                ],
              ),
            ],
          ),
          // Tab 3: Downloads
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/downloads',
                builder: (context, state) => const DownloadsManagerScreen(),
              ),
            ],
          ),
          // Tab 4: Settings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const GeneralSettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'performance',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const DevicePerformanceScreen(),
                  ),
                  GoRoute(
                    path: 'inference',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const InferenceSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'storage',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const StorageManagementScreen(),
                  ),
                  GoRoute(
                    path: 'about',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const AboutPrivacyScreen(),
                  ),
                  GoRoute(
                    path: 'diagnostics',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const DiagnosticsScreen(),
                  ),
                  GoRoute(
                    path: 'licences',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const LicencesScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

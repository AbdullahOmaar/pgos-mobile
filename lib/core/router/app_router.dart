import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pgos/app_build_info.dart';
import 'package:pgos/core/widgets/coming_soon_view.dart';
import 'package:pgos/features/auth/data/auth_providers.dart';
import 'package:pgos/features/auth/ui/login_view.dart';
import 'package:pgos/features/dashboard/ui/home_view.dart';
import 'package:pgos/features/environments/ui/environments_view.dart';
import 'package:pgos/features/gallery/ui/gallery_view.dart';
import 'package:pgos/features/issues/ui/issue_detail_view.dart';
import 'package:pgos/features/issues/ui/issues_view.dart';
import 'package:pgos/features/lifecycle/ui/lifecycle_view.dart';
import 'package:pgos/features/more/ui/more_view.dart';
import 'package:pgos/features/projects/ui/project_detail_view.dart';
import 'package:pgos/features/projects/ui/projects_view.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// التنقل التصريحي — مسارات عقود v1 (§6).
/// القشرة: تنقل سفلي 5 تبويبات (رئيسية/مشاريع/بنود/اختبار/المزيد).
/// الشاشات الحقيقية في P1-T6 (الاختبار وحده لسه «قريبًا» — P2-T1).
/// الحارس (P1-T5): بلا جلسة مالك ← /login؛ بجلسة مالك على /login أو /splash ← /home.
GoRouter buildAppRouter(
  AuthGateNotifier gate, {
  String initialLocation = '/splash',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: gate,
    redirect: (BuildContext context, GoRouterState state) {
      final location = state.matchedLocation;
      final signedIn = gate.signedIn;
      if (!signedIn && location != '/login' && location != '/splash') {
        return '/login';
      }
      if (signedIn && (location == '/login' || location == '/splash')) {
        return '/home';
      }
      return null;
    },
  routes: <RouteBase>[
    GoRoute(
      path: '/splash',
      builder: (BuildContext context, GoRouterState state) =>
          const SplashView(),
    ),
    GoRoute(
      path: '/login',
      builder: (BuildContext context, GoRouterState state) =>
          const LoginView(),
    ),
    GoRoute(
      path: '/gallery',
      builder: (BuildContext context, GoRouterState state) =>
          const GalleryView(),
    ),
    GoRoute(
      path: '/projects/:id',
      builder: (BuildContext context, GoRouterState state) =>
          ProjectDetailView(
        projectId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/issues/:identifier',
      builder: (BuildContext context, GoRouterState state) =>
          IssueDetailView(
        identifier: state.pathParameters['identifier']!,
      ),
    ),
    GoRoute(
      path: '/lifecycle',
      builder: (BuildContext context, GoRouterState state) =>
          const LifecycleView(),
    ),
    GoRoute(
      path: '/environments',
      builder: (BuildContext context, GoRouterState state) =>
          const EnvironmentsView(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (
        BuildContext context,
        GoRouterState state,
        StatefulNavigationShell shell,
      ) {
        return Scaffold(
          body: shell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: shell.goBranch,
            destinations: <NavigationDestination>[
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: AppLocalizations.of(context).nav_home,
              ),
              NavigationDestination(
                icon: const Icon(Icons.folder_outlined),
                selectedIcon: const Icon(Icons.folder),
                label: AppLocalizations.of(context).nav_projects,
              ),
              NavigationDestination(
                icon: const Icon(Icons.task_outlined),
                selectedIcon: const Icon(Icons.task),
                label: AppLocalizations.of(context).nav_issues,
              ),
              NavigationDestination(
                icon: const Icon(Icons.bug_report_outlined),
                selectedIcon: const Icon(Icons.bug_report),
                label: AppLocalizations.of(context).nav_testing,
              ),
              NavigationDestination(
                icon: const Icon(Icons.more_horiz),
                selectedIcon: const Icon(Icons.more_horiz),
                label: AppLocalizations.of(context).nav_more,
              ),
            ],
          ),
        );
      },
      branches: <StatefulShellBranch>[
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/home',
              builder: (BuildContext context, GoRouterState state) =>
                  const HomeView(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/projects',
              builder: (BuildContext context, GoRouterState state) =>
                  const ProjectsView(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/issues',
              builder: (BuildContext context, GoRouterState state) =>
                  IssuesView(projectId: state.extra as String?),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/testing',
              builder: (BuildContext context, GoRouterState state) =>
                  ComingSoonView(
                title: AppLocalizations.of(context).nav_testing,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/more',
              builder: (BuildContext context, GoRouterState state) =>
                  const MoreView(),
            ),
          ],
        ),
      ],
    ),
  ],
  );
}

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text(
              'اوس',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(AppBuildInfo.releaseLine),
          ],
        ),
      ),
    );
  }
}

import 'package:go_router/go_router.dart';

import '../features/shell/app_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/today',
  routes: <RouteBase>[
    GoRoute(
      path: '/today',
      name: 'today',
      builder: (context, state) => const AppShell(),
    ),
  ],
);

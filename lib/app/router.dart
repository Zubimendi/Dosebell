import 'package:go_router/go_router.dart';

import '../features/today/today_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/today',
  routes: <RouteBase>[
    GoRoute(
      path: '/today',
      name: 'today',
      builder: (context, state) => const TodayScreen(),
    ),
  ],
);

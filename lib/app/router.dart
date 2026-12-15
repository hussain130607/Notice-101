import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/notices/presentation/screens/notices_screen.dart';

part 'router.g.dart';

/// One screen, two entry points:
/// * `/`              the notice board
/// * `/notices/:id`   the board with that notice already opened (deep link)
GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const NoticesScreen(),
      routes: [
        GoRoute(
          path: 'notices/:id',
          builder: (context, state) =>
              NoticesScreen(initialOpenId: state.pathParameters['id']),
        ),
      ],
    ),
  ],
);

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = buildRouter();
  ref.onDispose(router.dispose);
  return router;
}

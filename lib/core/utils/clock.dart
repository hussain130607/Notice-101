import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

typedef Clock = DateTime Function();

/// The app's notion of "now". Tests override it to get stable time labels.
@Riverpod(keepAlive: true)
Clock clock(Ref ref) => DateTime.now;

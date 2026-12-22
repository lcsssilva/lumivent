import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'engine_api.dart';

/// The running engine, wired by the composition root.
final engineProvider = Provider<EngineApi>(
  (ref) => throw UnimplementedError('engineProvider'),
);

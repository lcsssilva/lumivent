import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the data comes from the simulated backend instead of the hardware.
///
/// The composition root overrides it (`LUMIVENT_BACKEND=fake`); features read
/// it to say so, for example in alert notifications and the diagnostics page.
final simulatedEngineProvider = Provider<bool>((ref) => false);

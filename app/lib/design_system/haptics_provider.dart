import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'haptics.dart';

/// Haptics at the user's chosen strength. Strength becomes a setting later.
final hapticsProvider = Provider<CalmHaptics>(
  (ref) => const CalmHaptics(HapticStrength.light),
);

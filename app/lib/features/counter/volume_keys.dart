import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The Android volume buttons as a counting input (MainActivity.kt).
///
/// While armed, the activity consumes volume-up and volume-down, so the
/// volume doesn't change, and reports one press per key-down (holding a
/// key doesn't repeat). Disarmed, the keys work as usual.
abstract interface class VolumeKeys {
  Future<void> setArmed(bool armed);

  /// One event per press while armed.
  Stream<void> get presses;
}

class PlatformVolumeKeys implements VolumeKeys {
  PlatformVolumeKeys([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel('beads/volume_keys') {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'press') _presses.add(null);
    });
  }

  final MethodChannel _channel;
  final _presses = StreamController<void>.broadcast();

  @override
  Stream<void> get presses => _presses.stream;

  @override
  Future<void> setArmed(bool armed) async {
    try {
      await _channel.invokeMethod<void>('setArmed', armed);
    } on MissingPluginException {
      // iOS and tests: there is no native side.
    }
  }
}

final volumeKeysProvider = Provider<VolumeKeys>((ref) => PlatformVolumeKeys());

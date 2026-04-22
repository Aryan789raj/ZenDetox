import 'package:flutter/services.dart';

class NativeBridgeService {
  static const _channel =
      MethodChannel('com.zendetox.dopamine_reset/native');

  // ── Accessibility ────────────────────────────────────────────────────────

  static Future<bool> isAccessibilityEnabled() async {
    try {
      return await _channel.invokeMethod('isAccessibilityEnabled') as bool;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
    } catch (_) {}
  }

  // ── Usage Access ─────────────────────────────────────────────────────────

  static Future<bool> isUsageAccessGranted() async {
    try {
      return await _channel.invokeMethod('isUsageAccessGranted') as bool;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openUsageAccessSettings() async {
    try {
      await _channel.invokeMethod('openUsageAccessSettings');
    } catch (_) {}
  }

  // ── Overlay ───────────────────────────────────────────────────────────────

  static Future<bool> canDrawOverlay() async {
    try {
      return await _channel.invokeMethod('canDrawOverlay') as bool;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestOverlayPermission() async {
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } catch (_) {}
  }

  // ── App Blocking ──────────────────────────────────────────────────────────

  static Future<void> updateBlockedApps(List<String> packageNames) async {
    try {
      await _channel.invokeMethod('updateBlockedApps', {
        'packages': packageNames,
      });
    } catch (_) {}
  }

  // ── Screen Time ───────────────────────────────────────────────────────────

  static Future<int> getScreenTimeMinutes(String packageName) async {
    try {
      return await _channel.invokeMethod('getScreenTime', {
            'package': packageName,
          }) as int;
    } catch (_) {
      return 0;
    }
  }

  // ── Installed Apps ────────────────────────────────────────────────────────

  static Future<List<Map<String, String>>> getInstalledApps() async {
    try {
      final result =
          await _channel.invokeMethod('getInstalledApps') as List<dynamic>;
      return result.map((item) {
        final map = item as Map<dynamic, dynamic>;
        return {
          'packageName': map['packageName']?.toString() ?? '',
          'appName': map['appName']?.toString() ?? '',
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }
}

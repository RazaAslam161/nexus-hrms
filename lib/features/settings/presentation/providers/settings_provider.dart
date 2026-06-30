import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';

/// Per-category notification delivery channels, mirroring the web app's
/// `NotificationPreferences` structure (leave / payroll / review /
/// announcement / system × email / in-app).
class NotificationPrefs {
  final Map<String, ({bool email, bool inApp})> categories;

  const NotificationPrefs(this.categories);

  static const List<String> categoryKeys = [
    'leave',
    'payroll',
    'review',
    'announcement',
    'system',
  ];

  factory NotificationPrefs.defaults() => const NotificationPrefs({
    'leave': (email: true, inApp: true),
    'payroll': (email: true, inApp: true),
    'review': (email: true, inApp: true),
    'announcement': (email: true, inApp: true),
    'system': (email: false, inApp: true),
  });

  factory NotificationPrefs.fromMap(Map<String, dynamic>? map) {
    if (map == null) return NotificationPrefs.defaults();
    final defaults = NotificationPrefs.defaults();
    final result = <String, ({bool email, bool inApp})>{};
    for (final key in categoryKeys) {
      final raw = map[key];
      if (raw is Map) {
        result[key] = (
          email: raw['email'] as bool? ?? defaults.categories[key]!.email,
          inApp: raw['inApp'] as bool? ?? defaults.categories[key]!.inApp,
        );
      } else {
        result[key] = defaults.categories[key]!;
      }
    }
    return NotificationPrefs(result);
  }

  Map<String, dynamic> toMap() => {
    for (final entry in categories.entries)
      entry.key: {'email': entry.value.email, 'inApp': entry.value.inApp},
  };

  NotificationPrefs copyWith(String key, {bool? email, bool? inApp}) {
    final next = Map<String, ({bool email, bool inApp})>.from(categories);
    final current = next[key] ?? (email: true, inApp: true);
    next[key] = (email: email ?? current.email, inApp: inApp ?? current.inApp);
    return NotificationPrefs(next);
  }
}

/// Streams the current user's saved notification preferences from their
/// Firestore `users/{uid}.notificationPrefs` field.
final notificationPrefsProvider = StreamProvider.autoDispose<NotificationPrefs>(
  (ref) {
    final user = ref.watch(currentUserProvider);
    final fs = ref.watch(firestoreProvider);
    if (user == null) {
      return Stream.value(NotificationPrefs.defaults());
    }
    return fs.collection('users').doc(user.uid).snapshots().map((doc) {
      return NotificationPrefs.fromMap(
        doc.data()?['notificationPrefs'] as Map<String, dynamic>?,
      );
    });
  },
);

final settingsControllerProvider = Provider.autoDispose(SettingsController.new);

class SettingsController {
  final Ref _ref;
  SettingsController(this._ref);

  Future<void> savePrefs(NotificationPrefs prefs) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;
    await _ref.read(firestoreProvider).collection('users').doc(user.uid).set({
      'notificationPrefs': prefs.toMap(),
    }, SetOptions(merge: true));
  }
}

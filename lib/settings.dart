import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'l10n.dart';
import 'movement_guide.dart';

/// User preferences shared across the app and persisted on the device.
class AppSettings extends ChangeNotifier {
  AppSettings({
    this.language = AppLanguage.zh,
    this.coach = GuideCoach.warm,
    this.voiceEnabled = true,
    this.keepScreenOn = false,
    this.defaultGroups = 2,
    this.defaultRestSeconds = 60,
    this.defaultSpeed = 1.0,
  });

  static const _channel = MethodChannel('liuya/settings');
  static const _guideChannel = MethodChannel('liuya/guide');

  AppLanguage language;
  GuideCoach coach;
  bool voiceEnabled;
  bool keepScreenOn;
  int defaultGroups;
  int defaultRestSeconds;
  double defaultSpeed;

  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    Map<Object?, Object?>? values;
    try {
      values = await _channel.invokeMethod<Map<Object?, Object?>>('get');
    } on MissingPluginException {
      // Running outside the Android host (e.g. widget tests): keep defaults.
    } on PlatformException {
      // Ignore storage errors and fall back to defaults.
    }
    if (values != null) {
      _apply(values);
    }
    if (!(values?.containsKey('coach') ?? false)) {
      try {
        final legacy = await _guideChannel.invokeMethod<String>('getCoach');
        if (legacy != null) {
          coach = GuideCoach.values.asNameMap()[legacy] ?? coach;
        }
      } on MissingPluginException {
        // Ignore.
      } on PlatformException {
        // Ignore.
      }
    }
    _loaded = true;
    notifyListeners();
  }

  void _apply(Map<Object?, Object?> values) {
    final lang = values['language'];
    if (lang is String) {
      language = AppLanguage.values.asNameMap()[lang] ?? AppLanguage.system;
    }
    final coachName = values['coach'];
    if (coachName is String) {
      coach = GuideCoach.values.asNameMap()[coachName] ?? coach;
    }
    if (values['voiceEnabled'] is bool) {
      voiceEnabled = values['voiceEnabled'] as bool;
    }
    if (values['keepScreenOn'] is bool) {
      keepScreenOn = values['keepScreenOn'] as bool;
    }
    if (values['defaultGroups'] is int) {
      defaultGroups = (values['defaultGroups'] as int).clamp(1, 99);
    }
    if (values['defaultRestSeconds'] is int) {
      defaultRestSeconds = (values['defaultRestSeconds'] as int).clamp(0, 3600);
    }
    if (values['defaultSpeed'] is num) {
      final speed = (values['defaultSpeed'] as num).toDouble();
      if (speed.isFinite && speed > 0) defaultSpeed = speed;
    }
  }

  Map<String, Object?> toMap() => {
        'language': language.name,
        'coach': coach.name,
        'voiceEnabled': voiceEnabled,
        'keepScreenOn': keepScreenOn,
        'defaultGroups': defaultGroups,
        'defaultRestSeconds': defaultRestSeconds,
        'defaultSpeed': defaultSpeed,
      };

  void update(void Function() change) {
    change();
    notifyListeners();
    unawaited(save());
  }

  Future<void> save() async {
    try {
      await _channel.invokeMethod<void>('set', toMap());
      await _guideChannel.invokeMethod<void>('setCoach', coach.name);
    } on MissingPluginException {
      // In-memory only when no platform channel is available.
    } on PlatformException {
      // Ignore storage errors.
    }
  }
}

class SettingsScope extends InheritedWidget {
  const SettingsScope({
    super.key,
    required this.settings,
    required super.child,
  });

  final AppSettings settings;

  @override
  bool updateShouldNotify(SettingsScope oldWidget) =>
      oldWidget.settings != settings;

  static AppSettings? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<SettingsScope>()
      ?.settings;

  static AppSettings of(BuildContext context) => maybeOf(context)!;
}

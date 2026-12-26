import 'package:flutter/material.dart';

import 'l10n.dart';
import 'movement_guide.dart';
import 'settings.dart';
import 'theme.dart';
import 'training_log.dart';

const appVersion = '1.3.3+9';

void showAboutBook(BuildContext context) {
  final l = L.of(context);
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.bookTitle),
      content: Text(l.aboutContent),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.close),
        ),
      ],
    ),
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.log});

  final TrainingLog log;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final settings = SettingsScope.of(context);
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => ScreenWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            _Section(
              title: l.languageLabel,
              children: [
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      for (final option in AppLanguage.values)
                        RadioListTile<AppLanguage>(
                          value: option,
                          groupValue: settings.language,
                          title: Text(option.label(l)),
                          onChanged: (value) {
                            if (value == null) return;
                            settings.update(() => settings.language = value);
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l.languageHint,
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ),
              ],
            ),
            _Section(
              title: l.coachVoice,
              children: [
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final coach in GuideCoach.values)
                            ChoiceChip(
                              label: Text(l.text(coach.label)),
                              selected: settings.coach == coach,
                              onSelected: (_) =>
                                  settings.update(() => settings.coach = coach),
                            ),
                        ],
                      ),
                      if (settings.language != AppLanguage.zh) ...[
                        const SizedBox(height: 8),
                        Text(
                          l.voiceLanguageNote,
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(l.voiceCues),
                        subtitle: Text(l.voiceCuesSubtitle),
                        value: settings.voiceEnabled,
                        onChanged: (value) => settings.update(
                            () => settings.voiceEnabled = value),
                      ),
                      SwitchListTile(
                        title: Text(l.keepAwake),
                        value: settings.keepScreenOn,
                        onChanged: (value) => settings.update(
                            () => settings.keepScreenOn = value),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            _Section(
              title: l.defaultWorkout,
              children: [
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      _OptionRow(
                        label: l.defaultGroups,
                        value: l.groups(settings.defaultGroups),
                        onTap: () => _choose<int>(
                          context,
                          title: l.defaultGroups,
                          values: [for (var i = 1; i <= 10; i++) i],
                          label: l.groups,
                          selected: settings.defaultGroups,
                          onSelected: (value) => settings.update(
                              () => settings.defaultGroups = value),
                        ),
                      ),
                      const Divider(height: 1),
                      _OptionRow(
                        label: l.defaultRest,
                        value: l.seconds(settings.defaultRestSeconds),
                        onTap: () => _choose<int>(
                          context,
                          title: l.defaultRest,
                          values: const [0, 30, 45, 60, 90, 120, 180, 300],
                          label: l.seconds,
                          selected: settings.defaultRestSeconds,
                          onSelected: (value) => settings.update(
                              () => settings.defaultRestSeconds = value),
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Expanded(child: Text(l.defaultPace)),
                            Flexible(
                              child: Wrap(
                                spacing: 6,
                                children: [
                                  for (final speed in const [0.8, 1.0, 1.2])
                                    ChoiceChip(
                                      label: Text('${speed.toStringAsFixed(1)}×'),
                                      selected: settings.defaultSpeed == speed,
                                      onSelected: (_) => settings.update(
                                          () => settings.defaultSpeed = speed),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l.defaultsHint,
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ),
              ],
            ),
            _Section(
              title: l.dataSection,
              children: [
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListenableBuilder(
                    listenable: log,
                    builder: (context, _) => Column(
                      children: [
                        _OptionRow(
                          label: l.recordSummary(log.setsCount, log.sessionsCount),
                          value: null,
                        ),
                        const Divider(height: 1),
                        _OptionRow(
                          label: l.clearHistory,
                          value: null,
                          trailing: const Icon(Icons.delete_outline_rounded,
                              color: Colors.redAccent),
                          onTap: log.setsCount == 0
                              ? null
                              : () => _confirmClear(context, l),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            _Section(
              title: l.aboutSection,
              children: [
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      _OptionRow(label: l.version, value: appVersion),
                      const Divider(height: 1),
                      _OptionRow(
                        label: l.offlineNote,
                        value: null,
                        onTap: () => showAboutBook(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, L l) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.clearHistoryConfirm),
        content: Text(l.clearHistoryContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.clear),
          ),
        ],
      ),
    );
    if (confirmed == true) await log.clearAll();
  }

  Future<void> _choose<T>(BuildContext context, {
    required String title,
    required List<T> values,
    required String Function(T) label,
    required T selected,
    required ValueChanged<T> onSelected,
  }) async {
    final choice = await showDialog<T>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final value in values)
                RadioListTile<T>(
                  value: value,
                  groupValue: selected,
                  title: Text(label(value)),
                  onChanged: (picked) {
                    if (picked != null) Navigator.of(context).pop(picked);
                  },
                ),
            ],
          ),
        ),
      ),
    );
    if (choice != null) onSelected(choice);
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      );
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.value,
    this.trailing,
    this.onTap,
  });

  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              if (value case final caption?)
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text(caption,
                      style: const TextStyle(color: muted, fontSize: 14)),
                ),
              if (trailing case final icon?) ...[
                const SizedBox(width: 8),
                icon,
              ] else if (onTap != null)
                const Icon(Icons.chevron_right_rounded, color: muted),
            ],
          ),
        ),
      );
}

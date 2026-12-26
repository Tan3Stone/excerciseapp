import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'history_page.dart';
import 'l10n.dart';
import 'library_page.dart';
import 'settings.dart';
import 'settings_page.dart';
import 'theme.dart';
import 'training_log.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(trainingSystemBars);
  runApp(const TrainingApp());
}

class TrainingApp extends StatefulWidget {
  const TrainingApp({
    super.key,
    this.openLog = TrainingLog.open,
    this.settings,
  });

  final Future<TrainingLog> Function() openLog;
  final AppSettings? settings;

  @override
  State<TrainingApp> createState() => _TrainingAppState();
}

class _TrainingAppState extends State<TrainingApp> {
  late final AppSettings _settings = widget.settings ?? AppSettings();

  @override
  void initState() {
    super.initState();
    unawaited(_settings.load());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _settings,
        builder: (context, _) => SettingsScope(
          settings: _settings,
          child: MaterialApp(
            title: L(
              languageOf(
                _settings.language == AppLanguage.system
                    ? WidgetsBinding.instance.platformDispatcher.locale
                    : localeFor(_settings.language),
              ),
            ).appTitle,
            debugShowCheckedModeBanner: false,
            theme: trainingTheme,
            locale: localeFor(_settings.language),
            supportedLocales: supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: _Startup(openLog: widget.openLog),
          ),
        ),
      );
}

class _Startup extends StatefulWidget {
  const _Startup({required this.openLog});

  final Future<TrainingLog> Function() openLog;

  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  late Future<TrainingLog> _opening;
  TrainingLog? _log;

  @override
  void initState() {
    super.initState();
    _opening = _open();
  }

  Future<TrainingLog> _open() async {
    final log = await widget.openLog();
    if (mounted) {
      _log = log;
    } else {
      await log.close();
    }
    return log;
  }

  @override
  void dispose() {
    if (_log case final log?) unawaited(log.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<TrainingLog>(
        future: _opening,
        builder: (context, snapshot) {
          final l = L.of(context);
          if (snapshot.hasData) return _Home(log: snapshot.requireData);
          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(title: Text(l.appTitle)),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l.cannotOpenLog),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => setState(() => _opening = _open()),
                        child: Text(l.retry),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(semanticsLabel: l.openingLibrary),
            ),
          );
        },
      );
}

class _Home extends StatefulWidget {
  const _Home({required this.log});

  final TrainingLog log;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> with WidgetsBindingObserver {
  int _page = 0;
  late DateTime _today;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _today = _scheduleDayChange();
  }

  DateTime _scheduleDayChange() {
    _midnight?.cancel();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now), _refreshDay);
    return DateUtils.dateOnly(now);
  }

  void _refreshDay() {
    final date = _scheduleDayChange();
    if (date != _today) setState(() => _today = date);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshDay();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      appBar: AppBar(
        title: switch (_page) {
          0 => Row(
              children: [
                const BrandMark(),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(l.appTitle, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          1 => Text(l.navHistory),
          _ => Text(l.navSettings),
        },
        actions: _page == 0
            ? [
                IconButton(
                  tooltip: l.aboutBook,
                  onPressed: () => showAboutBook(context),
                  icon: const Icon(Icons.info_outline_rounded),
                ),
                const SizedBox(width: 8),
              ]
            : null,
      ),
      body: IndexedStack(
        index: _page,
        children: [
          LibraryPage(log: widget.log, today: _today),
          HistoryPage(log: widget.log, today: _today),
          SettingsPage(log: widget.log),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (page) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() => _page = page);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view_rounded),
            label: l.navLibrary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_rounded),
            label: l.navHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            label: l.navSettings,
          ),
        ],
      ),
    );
  }
}

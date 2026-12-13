import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'history_page.dart';
import 'library_page.dart';
import 'theme.dart';
import 'training_log.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(trainingSystemBars);
  runApp(const TrainingApp());
}

class TrainingApp extends StatelessWidget {
  const TrainingApp({super.key, this.openLog = TrainingLog.open});

  final Future<TrainingLog> Function() openLog;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: '六艺训练',
        debugShowCheckedModeBanner: false,
        theme: trainingTheme,
        locale: const Locale('zh', 'CN'),
        supportedLocales: const [Locale('zh', 'CN')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: _Startup(openLog: openLog),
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
          if (snapshot.hasData) return _Home(log: snapshot.requireData);
          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('六艺训练')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('暂时无法打开训练记录'),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => setState(() => _opening = _open()),
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(semanticsLabel: '正在打开动作库'),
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
    return Scaffold(
      appBar: AppBar(
        title: _page == 0
            ? const Row(
                children: [
                  BrandMark(),
                  SizedBox(width: 10),
                  Text('六艺训练'),
                ],
              )
            : const Text('训练记录'),
        actions: _page == 0
            ? [
                IconButton(
                  tooltip: '关于本书',
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('《囚徒健身》第一卷'),
                      content: const Text(
                        '保罗·威德 著 · 谷红岩 译\n'
                        '北京科学技术出版社\n'
                        'ISBN 9787530467558\n\n'
                        '六艺十式及章末变式参照第一卷第 5 至 10 章。训练记录保存在本机。',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('关闭'),
                        ),
                      ],
                    ),
                  ),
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
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (page) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() => _page = page);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: '动作库',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            label: '训练记录',
          ),
        ],
      ),
    );
  }
}

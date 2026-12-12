import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/meds_storage.dart';
import 'services/alarm_service.dart';
import 'services/native_bridge.dart';
import 'screens/home_screen.dart';
import 'screens/reminders_screen.dart';
import 'screens/medicine_library_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/medical_records_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/alarm_screen.dart';
import 'widgets/app_drawer.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Full screen immersive sticky mode
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final storage = MedsStorage();
  await storage.init();

  void openAlarmForReminderId(String reminderId) async {
    final match = storage.reminders.where((r) => r.id == reminderId).toList();
    if (match.isEmpty) return;
    await NativeBridge.wakeUpScreen();
    final navState = navigatorKey.currentState;
    if (navState != null) {
      navState.push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => AlarmScreen(
            reminder: match.first,
            storage: storage,
          ),
        ),
      );
    }
  }

  NativeBridge.setAlarmIntentHandler(openAlarmForReminderId);

  late final AlarmService alarmService;
  alarmService = AlarmService(
    storage: storage,
    onAlarmTriggered: (reminder) async {
      await NativeBridge.wakeUpScreen();
      final navState = navigatorKey.currentState;
      if (navState != null) {
        navState
            .push(
              MaterialPageRoute(
                fullscreenDialog: true,
                builder: (_) => AlarmScreen(
                  reminder: reminder,
                  storage: storage,
                ),
              ),
            )
            .then((_) {
          alarmService.dismissOrSnooze(reminder.id);
        });
      }
    },
  );
  alarmService.start();

  runApp(MedsTimeApp(
    storage: storage,
    onLaunchPendingAlarm: openAlarmForReminderId,
  ));
}

class MedsTimeApp extends StatelessWidget {
  final MedsStorage storage;
  final void Function(String reminderId) onLaunchPendingAlarm;

  const MedsTimeApp({
    super.key,
    required this.storage,
    required this.onLaunchPendingAlarm,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'MedsTime!',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F151C),
            colorScheme: const ColorScheme.dark(
              primary: Colors.tealAccent,
              secondary: Colors.teal,
              surface: Color(0xFF16212D),
              onPrimary: Color(0xFF00382E),
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF16212D),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF141D26),
              elevation: 0,
              titleTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              iconTheme: IconThemeData(color: Colors.white),
            ),
          ),
          home: storage.isLoaded
              ? MedsShell(
                  storage: storage,
                  onLaunchPendingAlarm: onLaunchPendingAlarm,
                )
              : const Scaffold(
                  backgroundColor: Color(0xFF0F151C),
                  body: Center(
                    child: CircularProgressIndicator(color: Colors.tealAccent),
                  ),
                ),
        );
      },
    );
  }
}

class MedsShell extends StatefulWidget {
  final MedsStorage storage;
  final void Function(String reminderId) onLaunchPendingAlarm;

  const MedsShell({
    super.key,
    required this.storage,
    required this.onLaunchPendingAlarm,
  });

  @override
  State<MedsShell> createState() => _MedsShellState();
}

class _MedsShellState extends State<MedsShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _sectionIndex = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final pendingId = await NativeBridge.consumePendingAlarmId();
      if (pendingId != null && pendingId.isNotEmpty) {
        widget.onLaunchPendingAlarm(pendingId);
      }
    });
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _navigateTo(int index) {
    setState(() => _sectionIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final storage = widget.storage;

    final pages = [
      HomeScreen(storage: storage, onOpenDrawer: _openDrawer, onNavigateSection: _navigateTo),
      RemindersScreen(storage: storage, onOpenDrawer: _openDrawer),
      MedicineLibraryScreen(storage: storage, onOpenDrawer: _openDrawer),
      HistoryScreen(storage: storage, onOpenDrawer: _openDrawer),
      ProfileScreen(storage: storage, onOpenDrawer: _openDrawer),
      MedicalRecordsScreen(storage: storage, onOpenDrawer: _openDrawer),
      SettingsScreen(storage: storage, onOpenDrawer: _openDrawer),
    ];

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF0F151C),
      drawer: AppDrawer(
        storage: storage,
        activeIndex: _sectionIndex,
        onSelectSection: _navigateTo,
      ),
      body: IndexedStack(
        index: _sectionIndex,
        children: pages,
      ),
    );
  }
}

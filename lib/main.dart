import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/meds_storage.dart';
import 'services/alarm_service.dart';
import 'services/native_bridge.dart';
import 'screens/home_screen.dart';
import 'screens/alarm_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI styling
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0F151C),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  final storage = MedsStorage();
  await storage.init();

  // Start Background/Active Alarm Service
  late final AlarmService alarmService;
  alarmService = AlarmService(
    storage: storage,
    onAlarmTriggered: (reminder) async {
      await NativeBridge.wakeUpScreen();

      final navState = navigatorKey.currentState;
      if (navState != null) {
        navState.push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => AlarmScreen(
              reminder: reminder,
              storage: storage,
            ),
          ),
        ).then((_) {
          alarmService.dismissOrSnooze(reminder.id);
        });
      }
    },
  );
  alarmService.start();

  runApp(MedsTimeApp(storage: storage));
}

class MedsTimeApp extends StatelessWidget {
  final MedsStorage storage;

  const MedsTimeApp({super.key, required this.storage});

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
              ? HomeScreen(storage: storage)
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

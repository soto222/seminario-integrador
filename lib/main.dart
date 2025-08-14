import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:moodi_app/helpers/notificaciones_helper.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

// PANTALLAS
import 'package:moodi_app/screens/login_screen.dart';
import 'package:moodi_app/screens/register_screen.dart';
import 'package:moodi_app/screens/welcome_screen.dart';
import 'package:moodi_app/screens/chatscreen.dart';
import 'package:moodi_app/screens/diario_screen.dart';
import 'package:moodi_app/screens/emotion_entry_screen.dart';
import 'package:moodi_app/screens/history_screen.dart';
import 'package:moodi_app/screens/emotional_history_screen.dart';
import 'package:moodi_app/screens/challenge_history_screen.dart';
import 'package:moodi_app/screens/diario_historial_screen.dart';
import 'package:moodi_app/screens/desafiosscreen.dart';
import 'package:moodi_app/screens/resources_screen.dart';
import 'package:moodi_app/screens/support_lines_screen.dart';
import 'package:moodi_app/screens/calendar_screen.dart';
import 'package:moodi_app/screens/perfil_screen.dart';
import 'package:moodi_app/screens/MeditacionScreen.dart';
import 'package:moodi_app/screens/RespiracionScreen.dart';
import 'package:moodi_app/screens/medicamentos_screen.dart';
import 'package:moodi_app/screens/AgregarMedicamentoScreen.dart';
import 'package:moodi_app/screens/detalle_medicamento_screen.dart';
import 'package:moodi_app/screens/historial_medicacion_screen.dart';
import 'package:moodi_app/screens/webview_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificacionesHelper.inicializar();

  // Iniciar Firebase
  await Firebase.initializeApp();

  // Para escritorio
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Asegurar que la base local esté lista
  final db = await DatabaseHelper.instance.db;

  // Buscar sesión Firebase
  final firebaseUser = FirebaseAuth.instance.currentUser;

  // Buscar sesión local
  final sesionLocal = await db.query('sesion');

  // Determinar pantalla de inicio
  String rutaInicial = '/login';
  if (firebaseUser != null || sesionLocal.isNotEmpty) {
    rutaInicial = '/welcome';
  }

  // Ejecutar la app
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(MyApp(inicio: rutaInicial));
}

class MyApp extends StatelessWidget {
  final String inicio;

  const MyApp({super.key, required this.inicio});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Moodi',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: inicio,
      routes: {
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/welcome': (context) => WelcomeScreen(),
        '/chat': (context) => ChatScreen(),
        '/diario': (context) => DiarioScreen(),
        '/emociones': (context) => EmotionEntryScreen(),
        '/historial': (context) => HistoryScreen(),
        '/historial_emociones': (context) => EmotionalHistoryScreen(),
        '/historial_desafios': (context) => ChallengeHistoryScreen(),
        '/historial_diario': (context) => const DiarioHistorialScreen(),
        '/desafios': (context) => DesafiosScreen(),
        '/recursos': (context) => ResourcesScreen(),
        '/lineas': (context) => SupportLinesScreen(),
        '/calendario': (context) => CalendarScreen(),
        '/perfil': (context) => const PerfilScreen(),
        '/meditacion': (context) => const MeditacionScreen(),
        '/respiracion': (context) => const RespiracionScreen(),
        '/medicamentos': (context) => MedicamentosScreen(),
        '/agregar_medicamento': (context) => AgregarMedicamentoScreen(),
        '/detalle_medicamento': (context) => DetalleMedicamentoScreen(),
        '/historial_medicacion': (context) => HistorialMedicacionScreen(),
        '/webview': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as String;
          return WebViewScreen(url: args);
        },
      },
    );
  }
}

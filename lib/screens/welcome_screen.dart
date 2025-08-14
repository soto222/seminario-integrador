import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:sqflite/sqflite.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:moodi_app/database/sincronizacion_helper.dart';
import 'package:moodi_app/components/custom_drawer.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  Map<String, dynamic>? usuario;
  String? apodo;
  String chiste = '';
  String fraseDelDia = '';
  String mensajeProfundo = '';

  final List<String> chistes = [
    "¿Por qué el libro de matemáticas estaba triste? Porque tenía demasiados problemas.",
    "¿Qué hace una abeja en el gimnasio? ¡Zum-ba!",
    "¿Qué le dice una neurona a otra? ¡Nos vemos en la sinapsis!",
    "¿Cómo se despiden los químicos? Ácido un placer.",
    "¿Cómo se llama el primo vegano de Bruce Lee? Broco Lee.",
    "¿Qué le dice una impresora a otra?: ¿Esa hoja es tuya o es una impresión mía?",
    "¿Cuál es el último animal que subió al arca de Noé? El del-fin.",
    "¿Cómo se dice pañuelo en japonés? ¡Saka-moko!",
    "¿Qué hace un mudo bailando? Una mudanza.",
    "¿Sabes por qué no se puede discutir con un DJ? Porque siempre están cambiando de tema.",
    "¿Te cuento un chiste verde rápido? Una lechuga en una moto",
    "¿te cuento un chiste verde? Espera que madure",
    "¿Por qué los robots no tienen amigos? Porque son todos circuitos cerrados.",
    "¿cual es la verdura que merienda? tomate",
    "¿Cuál es el colmo de Batman? Que le Robin",
  ];

  final Map<int, String> frasesPorDia = {
    0: "Hoy es domingo, descansa y recarga energías.",
    1: "Hoy es Lunes: un nuevo comienzo, aprovechá cada momento.",
    2: "Hoy es Martes: seguí con fuerza, ya diste el primer paso.",
    3: "Hoy es Miércoles: ya vas por la mitad, no te detengas.",
    4: "Hoy es Jueves: casi lo lográs, seguí con todo.",
    5: "Hoy es Viernes y tu cuerpo lo sabe: celebrá tus logros de la semana.",
    6: "Sábado: tomate un tiempo para vos.",
  };

  final Map<int, String> mensajesProfundos = {
    0: "La calma que buscás está dentro tuyo. Respirá y reencontrate.",
    1: "Cada lunes es una oportunidad para volver a empezar con fuerza.",
    2: "Sos más fuerte de lo que creés. Lo estás haciendo bien.",
    3: "Aunque el camino sea difícil, cada paso cuenta. No estás solx.",
    4: "Tu historia no termina hoy. Aún queda mucho por vivir.",
    5: "Este viernes recordá: merecés paz, amor y descanso.",
    6: "Que tu sábado sea un regalo para el alma. Cuidate.",
  };

  @override
  void initState() {
    super.initState();
    _elegirChisteYFrase();
    _chequearConexionYSincronizar();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cargarUsuario();
  }

  Future<void> _cargarUsuario() async {
    final db = await DatabaseHelper.instance.db;

    final session = await db.query('sesion', limit: 1);
    if (session.isNotEmpty) {
      final email = session.first['email'];
      final res = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (res.isNotEmpty) {
        setState(() {
          usuario = res.first;
          apodo = res.first['apodo']?.toString() ?? '';
        });
      }
    }
  }

  void _elegirChisteYFrase() {
    final random = Random();
    final dia = DateTime.now().weekday % 7;
    setState(() {
      chiste = chistes[random.nextInt(chistes.length)];
      fraseDelDia = frasesPorDia[dia] ?? '';
      mensajeProfundo = mensajesProfundos[dia] ?? '';
    });
  }

  void _chequearConexionYSincronizar() async {
    final conexion = await Connectivity().checkConnectivity();
    if (conexion != ConnectivityResult.none) {
      final db = await DatabaseHelper.instance.database;
      await subirEmocionesNoSincronizadas(db);
      await bajarEmocionesDesdeFirebase(db);
      await subirDiarioNoSincronizado(db);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8FF),
      drawer: CustomDrawer(
        onLogout: () {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/login', (route) => false);
        },
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.black),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        centerTitle: true,
        title: const Text(
          'MOODI',
          style: TextStyle(
            color: Color.fromARGB(255, 27, 6, 4),
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 20, bottom: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (apodo != null && apodo!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    '¡Hola, $apodo! 🐨',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Lottie.asset(
                'assets/lottie/koala.json',
                width: 220,
                height: 220,
                repeat: true,
                animate: true,
              ),
              const SizedBox(height: 20),
              _buildDialogBubble('${'Soy Moodi'}! 🐨'),
              const SizedBox(height: 12),
              _buildDialogBubble(fraseDelDia),
              const SizedBox(height: 12),
              _buildDialogBubble('Te tiro un Moodichiste: "$chiste"'),
              if (mensajeProfundo.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildDialogBubble(mensajeProfundo),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialogBubble(String text) {
    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF).withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, offset: Offset(0, 3), blurRadius: 5),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, color: Color(0xFF333333)),
      ),
    );
  }
}

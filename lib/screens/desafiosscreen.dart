import 'package:flutter/material.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class DesafiosScreen extends StatefulWidget {
  const DesafiosScreen({super.key});

  @override
  State<DesafiosScreen> createState() => _DesafiosScreenState();
}

class _DesafiosScreenState extends State<DesafiosScreen> {
  List<Map<String, String>> desafios = [];
  Set<String> completados = {};
  int nivel = 1;
  int totalCompletados = 0;

  final List<Map<String, String>> TODOS_LOS_DESAFIOS = [
    {
      'id': '1',
      'titulo': 'Caminar 10 minutos',
      'descripcion': 'Una caminata corta puede mejorar tu estado de ánimo.',
    },
    {
      'id': '2',
      'titulo': 'Escribir 3 cosas por las que estás agradecido',
      'descripcion': 'Practicar gratitud mejora el bienestar emocional.',
    },
    {
      'id': '3',
      'titulo': 'Respirar profundamente por 2 minutos',
      'descripcion': 'Una pausa para respirar ayuda a reducir la ansiedad.',
    },
    {
      'id': '4',
      'titulo': 'Beber un vaso de agua',
      'descripcion': 'La hidratación mejora tu energía y concentración.',
    },
    {
      'id': '5',
      'titulo': 'Estirarte por 5 minutos',
      'descripcion': 'El movimiento físico ayuda a liberar tensión.',
    },
    {
      'id': '6',
      'titulo': 'Escuchar una canción que te guste',
      'descripcion': 'La música puede cambiar tu estado emocional.',
    },
    {
      'id': '7',
      'titulo': 'Escribir en tu diario',
      'descripcion': 'Expresar lo que sientes mejora tu autoconciencia.',
    },
  ];

  final int DESAFIOS_PARA_NIVEL = 5;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    await _crearTabla();
    _seleccionarDesafios();
    await _cargarProgreso();
  }

  Future<void> _crearTabla() async {
    final db = await DatabaseHelper.instance.db;
    await db.execute('''
      CREATE TABLE IF NOT EXISTS desafios_estado (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        desafioId TEXT,
        fecha TEXT
      );
    ''');
  }

  String _fechaHoy() => DateTime.now().toIso8601String().split('T')[0];

  void _seleccionarDesafios() {
    final fecha = _fechaHoy();
    final seed = fecha.runes.fold(0, (acc, r) => acc + r);
    int random(int i) => (seed + i * 13) % TODOS_LOS_DESAFIOS.length;
    final usados = <int>{};
    final seleccionados = <Map<String, String>>[];

    for (int i = 0; i < 3; i++) {
      int index = random(i);
      while (usados.contains(index)) {
        index = (index + 1) % TODOS_LOS_DESAFIOS.length;
      }
      usados.add(index);
      seleccionados.add(TODOS_LOS_DESAFIOS[index]);
    }

    setState(() {
      desafios = seleccionados;
    });
  }

  Future<void> _cargarProgreso() async {
    final db = await DatabaseHelper.instance.db;
    final fecha = _fechaHoy();

    final rows = await db.query(
      'desafios_estado',
      where: 'fecha = ?',
      whereArgs: [fecha],
    );

    final completadosHoy = rows.map((e) => e['desafioId'].toString()).toSet();

    final total =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM desafios_estado'),
        ) ??
        0;

    setState(() {
      completados = completadosHoy;
      totalCompletados = total;
      nivel = (total ~/ DESAFIOS_PARA_NIVEL) + 1;
    });
  }

  Future<void> _alternarDesafio(String id) async {
    if (completados.contains(id)) return;
    final db = await DatabaseHelper.instance.db;
    final fecha = _fechaHoy();

    final desafio = TODOS_LOS_DESAFIOS.firstWhere((d) => d['id'] == id);

    await db.insert('desafios_estado', {'desafioId': id, 'fecha': fecha});

    await db.insert('historial_desafios', {
      'desafioId': id,
      'titulo': desafio['titulo'],
      'descripcion': desafio['descripcion'],
      'fecha': fecha,
    });

    await _subirDesafioAFirebase(
      id,
      desafio['titulo']!,
      desafio['descripcion']!,
      fecha,
    );

    await _cargarProgreso();
  }

  Future<void> _subirDesafioAFirebase(
    String id,
    String titulo,
    String descripcion,
    String fecha,
  ) async {
    final conectividad = await Connectivity().checkConnectivity();
    if (conectividad == ConnectivityResult.none) return;

    final db = await DatabaseHelper.instance.db;
    final sesion = await DatabaseHelper.instance.getSession();
    final email = sesion?['email'];

    if (email == null) return;

    final ref = FirebaseDatabase.instance.ref('desafios_completados');
    await ref.push().set({
      'desafioId': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'fecha': fecha,
      'email': email,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Desafíos del Día')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Nivel: $nivel',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: desafios.length,
                itemBuilder: (context, index) {
                  final item = desafios[index];
                  final estaCompletado = completados.contains(item['id']);
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      onTap: () => _alternarDesafio(item['id']!),
                      leading: Checkbox(
                        value: estaCompletado,
                        onChanged: (_) => _alternarDesafio(item['id']!),
                      ),
                      title: Text(item['titulo']!),
                      subtitle: Text(item['descripcion']!),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

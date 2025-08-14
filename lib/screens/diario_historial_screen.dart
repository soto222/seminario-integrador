import 'package:flutter/material.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';

class DiarioHistorialScreen extends StatefulWidget {
  const DiarioHistorialScreen({super.key});

  @override
  State<DiarioHistorialScreen> createState() => _DiarioHistorialScreenState();
}

class _DiarioHistorialScreenState extends State<DiarioHistorialScreen> {
  List<Map<String, dynamic>> historial = [];

  @override
  void initState() {
    super.initState();
    sincronizarYcargarHistorial();
  }

  Future<void> sincronizarYcargarHistorial() async {
    final db = await DatabaseHelper.instance.db;

    // Crear tabla si no existe (con id como TEXT para compatibilidad con Firebase)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS diario (
        id TEXT PRIMARY KEY,
        color TEXT,
        clima TEXT,
        nota TEXT,
        cartaFuturo TEXT,
        cajaGritos TEXT,
        fecha TEXT,
        email TEXT,
        sincronizado INTEGER
      );
    ''');

    final conectividad = await Connectivity().checkConnectivity();
    if (conectividad != ConnectivityResult.none) {
      await _bajarDesdeFirebase(db);
    }

    final sesion = await DatabaseHelper.instance.getSession();
    final email = sesion?['email'];

    // 🔥 Eliminar duplicados antiguos por fecha y email
    await db.execute('''
  DELETE FROM diario
  WHERE rowid NOT IN (
    SELECT MIN(rowid)
    FROM diario
    GROUP BY fecha, email
  );
''');

    final result = await db.query(
      'diario',
      where: 'email = ?',
      whereArgs: [email],
      orderBy: 'fecha DESC',
    );

    setState(() {
      historial.clear();
      historial = result;
    });
  }

  Future<void> _bajarDesdeFirebase(Database db) async {
    final ref = FirebaseDatabase.instance.ref('diario');
    final snapshot = await ref.get();

    if (snapshot.exists && snapshot.value != null) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);

      for (final entry in data.entries) {
        final diario = Map<String, dynamic>.from(entry.value);

        final existe = await db.query(
          'diario',
          where: 'id = ?',
          whereArgs: [entry.key], // usamos la clave del nodo como ID
        );

        if (existe.isEmpty) {
          await db.insert('diario', {
            'id': entry.key,
            'color': diario['color'],
            'clima': diario['clima'],
            'nota': diario['nota'],
            'cartaFuturo': diario['cartaFuturo'],
            'cajaGritos': diario['cajaGritos'],
            'fecha': diario['fecha'],
            'email': diario['email'],
            'sincronizado': 1,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial del Diario Emocional')),
      body: historial.isEmpty
          ? const Center(child: Text('Aún no escribiste en tu diario.'))
          : ListView.builder(
              itemCount: historial.length,
              itemBuilder: (context, index) {
                final item = historial[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(
                      '🗓️ ${item['fecha']?.toString().split('T').first ?? 'Sin fecha'}',
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item['clima'] != null &&
                            item['clima'].toString().isNotEmpty)
                          Text('🌦️ Clima emocional: ${item['clima']}'),
                        if (item['nota'] != null &&
                            item['nota'].toString().isNotEmpty)
                          Text('📝 Nota: ${item['nota']}'),
                        if (item['cartaFuturo'] != null &&
                            item['cartaFuturo'].toString().isNotEmpty)
                          Text('📬 Carta al futuro: ${item['cartaFuturo']}'),
                        if (item['cajaGritos'] != null &&
                            item['cajaGritos'].toString().isNotEmpty)
                          Text('📦 Caja de gritos: ${item['cajaGritos']}'),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';

class EmotionalHistoryScreen extends StatefulWidget {
  const EmotionalHistoryScreen({super.key});

  @override
  State<EmotionalHistoryScreen> createState() => _EmotionalHistoryScreenState();
}

class _EmotionalHistoryScreenState extends State<EmotionalHistoryScreen> {
  List<Map<String, dynamic>> emociones = [];

  @override
  void initState() {
    super.initState();
    sincronizarYcargarEmociones();
  }

  Future<void> sincronizarYcargarEmociones() async {
    final db = await DatabaseHelper.instance.db;

    // Asegurarse que la tabla exista
    await db.execute('''
    CREATE TABLE IF NOT EXISTS emociones (
      id TEXT PRIMARY KEY,
      emotion TEXT,
      note TEXT,
      date TEXT,
      email TEXT,
      sincronizado INTEGER
    );
  ''');

    // Si hay conexión, bajar desde Firebase
    final conectividad = await Connectivity().checkConnectivity();
    if (conectividad != ConnectivityResult.none) {
      await _bajarDesdeFirebase(db);
    }

    // 🔐 Obtener el email del usuario logueado
    final sesion = await DatabaseHelper.instance.getSession();
    final email = sesion?['email'];

    if (email == null) return;

    // 🔎 Traer solo emociones del usuario logueado
    final result = await db.query(
      'emociones',
      where: 'email = ?',
      whereArgs: [email],
      orderBy: 'date DESC',
    );

    setState(() => emociones = result);
  }

  Future<void> _bajarDesdeFirebase(Database db) async {
    final ref = FirebaseDatabase.instance.ref('emociones');
    final snapshot = await ref.get();

    if (snapshot.exists && snapshot.value != null) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);

      for (final entry in data.entries) {
        final emocion = Map<String, dynamic>.from(entry.value);

        // Verificar si ya está en SQLite
        final existe = await db.query(
          'emociones',
          where: 'id = ?',
          whereArgs: [emocion['id']],
        );

        if (existe.isEmpty) {
          await db.insert('emociones', {
            'id': emocion['id'],
            'emotion': emocion['emotion'],
            'note': emocion['note'],
            'date': emocion['date'],
            'email': emocion['email'],
            'sincronizado': 1,
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Emociones')),
      body: emociones.isEmpty
          ? const Center(child: Text('No registraste emociones todavía.'))
          : ListView.builder(
              itemCount: emociones.length,
              itemBuilder: (_, i) {
                final e = emociones[i];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: Text(
                      e['emotion'] ?? '',
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(e['note'] ?? ''),
                    subtitle: Text(
                      '🗓️ ${e['date']?.toString().split('T').first ?? ''}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

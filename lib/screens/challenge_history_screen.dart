import 'package:flutter/material.dart';
import 'package:moodi_app/database/database_helper.dart';

class ChallengeHistoryScreen extends StatefulWidget {
  const ChallengeHistoryScreen({super.key});

  @override
  State<ChallengeHistoryScreen> createState() => _ChallengeHistoryScreenState();
}

class _ChallengeHistoryScreenState extends State<ChallengeHistoryScreen> {
  List<Map<String, dynamic>> historial = [];

  @override
  void initState() {
    super.initState();
    cargarHistorial();
  }

  Future<void> cargarHistorial() async {
    final db = await DatabaseHelper.instance.db;

    await db.execute('''
      CREATE TABLE IF NOT EXISTS historial_desafios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        desafioId TEXT,
        titulo TEXT,
        descripcion TEXT,
        fecha TEXT
      );
    ''');

    final result = await db.query('historial_desafios', orderBy: 'fecha DESC');
    setState(() => historial = result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Desafíos Completados')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: historial.isEmpty
            ? const Center(
                child: Text(
                  'Aún no has completado desafíos.',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              )
            : ListView.builder(
                itemCount: historial.length,
                itemBuilder: (_, i) {
                  final item = historial[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['titulo'] ?? '',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4a90e2),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['descripcion'] ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['fecha'] ?? '',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

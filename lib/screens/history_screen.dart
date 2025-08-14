import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:moodi_app/database/database_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> entries = [];
  List<Map<String, dynamic>> filteredEntries = [];
  String filterEmotion = '';
  String filterDate = '';
  Map<String, int> emotionCounts = {
    '😊': 0,
    '😔': 0,
    '😠': 0,
    '😳': 0,
    '😌': 0,
  };

  @override
  void initState() {
    super.initState();
    fetchEntries();
  }

  Future<void> fetchEntries() async {
    final db = await DatabaseHelper.instance.db;
    await db.execute(
      'CREATE TABLE IF NOT EXISTS emociones (id INTEGER PRIMARY KEY AUTOINCREMENT, emotion TEXT, note TEXT, date TEXT);',
    );

    final result = await db.query('emociones', orderBy: 'date DESC');
    setState(() {
      entries = result;
      filteredEntries = result;
      updateEmotionCounts(result);
    });
  }

  void updateEmotionCounts(List<Map<String, dynamic>> data) {
    final counts = {'😊': 0, '😔': 0, '😠': 0, '😳': 0, '😌': 0};
    for (var entry in data) {
      if (counts.containsKey(entry['emotion'])) {
        counts[entry['emotion']] = counts[entry['emotion']]! + 1;
      }
    }
    setState(() => emotionCounts = counts);
  }

  Future<void> deleteEntry(int id) async {
    final db = await DatabaseHelper.instance.db;
    await db.delete('emociones', where: 'id = ?', whereArgs: [id]);

    final updatedEntries = entries.where((e) => e['id'] != id).toList();
    setState(() {
      entries = updatedEntries;
      filteredEntries = updatedEntries;
      updateEmotionCounts(updatedEntries);
    });
  }

  void applyFilters() {
    List<Map<String, dynamic>> filtered = List.from(entries);
    if (filterEmotion.isNotEmpty) {
      filtered = filtered.where((e) => e['emotion'] == filterEmotion).toList();
    }
    if (filterDate.isNotEmpty) {
      filtered = filtered
          .where((e) => (e['date'] as String).startsWith(filterDate))
          .toList();
    }
    setState(() => filteredEntries = filtered);
  }

  String? getMostFrequentEmotion(List<Map<String, dynamic>> data) {
    final counts = <String, int>{};
    for (var entry in data) {
      counts[entry['emotion']] = (counts[entry['emotion']] ?? 0) + 1;
    }

    int maxCount = 0;
    List<String> emotionsWithMax = [];

    for (var e in counts.entries) {
      if (e.value > maxCount) {
        maxCount = e.value;
        emotionsWithMax = [e.key];
      } else if (e.value == maxCount && maxCount > 0) {
        emotionsWithMax.add(e.key);
      }
    }

    if (emotionsWithMax.length == 1) return emotionsWithMax.first;
    if (emotionsWithMax.length > 1) return 'EMPATE';
    return null;
  }

  String getMotivationMessage(String? emotion) {
    switch (emotion) {
      case '😊':
        return 'Parece que estás teniendo buenos días. ¡Seguí así!';
      case '😔':
        return 'Recuerda que cada día es una oportunidad para sentirte mejor.';
      case '😠':
        return 'Está bien sentir enojo. Respirá hondo y seguí adelante.';
      case '😳':
        return 'El nerviosismo es parte de crecer. Confía en vos.';
      case '😌':
        return 'Qué bueno que te sentís en calma. Disfrutalo.';
      case 'EMPATE':
        return 'Tus emociones están equilibradas, no predomina ninguna en particular.';
      default:
        return 'Aún no hay suficientes registros para un resumen.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final mostFrequent = getMostFrequentEmotion(entries);
    final motivation = getMotivationMessage(mostFrequent);

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Emociones')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Filtrar por emoción',
              ),
              onChanged: (v) => setState(() => filterEmotion = v),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Filtrar por fecha (YYYY-MM-DD)',
              ),
              onChanged: (v) => setState(() => filterDate = v),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: applyFilters,
              child: const Text('Aplicar Filtros'),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📊 Conteo de emociones:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('😊 Alegría: ${emotionCounts['😊']}'),
                  Text('😔 Tristeza: ${emotionCounts['😔']}'),
                  Text('😠 Enojo: ${emotionCounts['😠']}'),
                  Text('😳 Nerviosismo: ${emotionCounts['😳']}'),
                  Text('😌 Calma: ${emotionCounts['😌']}'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    '⭐ Emoción predominante:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (mostFrequent != null && mostFrequent != 'EMPATE')
                    Text(mostFrequent, style: const TextStyle(fontSize: 32)),
                  Text(motivation, textAlign: TextAlign.center),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filteredEntries.isEmpty
                  ? const Center(child: Text('No hay emociones registradas.'))
                  : ListView.builder(
                      itemCount: filteredEntries.length,
                      itemBuilder: (_, i) {
                        final item = filteredEntries[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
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
                                item['emotion'],
                                style: const TextStyle(fontSize: 28),
                              ),
                              Text(
                                item['note'] ?? '',
                                style: const TextStyle(fontSize: 16),
                              ),
                              Text(
                                DateTime.tryParse(
                                      item['date'],
                                    )?.toLocal().toString() ??
                                    '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: TextButton(
                                  onPressed: () => deleteEntry(item['id']),
                                  child: const Text(
                                    'Eliminar',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ),
                            ],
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

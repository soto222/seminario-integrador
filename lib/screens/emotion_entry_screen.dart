import 'package:flutter/material.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_database/firebase_database.dart';

class EmotionEntryScreen extends StatefulWidget {
  const EmotionEntryScreen({super.key});

  @override
  State<EmotionEntryScreen> createState() => _EmotionEntryScreenState();
}

class _EmotionEntryScreenState extends State<EmotionEntryScreen> {
  final TextEditingController noteController = TextEditingController();
  String? selectedEmotion;

  final List<String> emotions = ['😊', '😔', '😠', '😳', '😌'];

  Future<void> saveEntry() async {
    final note = noteController.text.trim();

    if (selectedEmotion == null || note.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completá todos los campos.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final db = await DatabaseHelper.instance.db;
    final sesion = await DatabaseHelper.instance.getSession();
    final email = sesion?['email'];

    if (email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ No hay usuario en sesión')),
      );
      return;
    }

    final now = DateTime.now().toIso8601String();
    final emocionId = const Uuid().v4();

    // ✅ Guardar solo en emociones
    await db.insert('emociones', {
      'id': emocionId,
      'emotion': selectedEmotion!,
      'note': note,
      'date': now,
      'email': email,
      'sincronizado': 0,
    });

    // 🔼 Subir solo emociones a Firebase
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity != ConnectivityResult.none) {
      final ref = FirebaseDatabase.instance.ref();
      await ref.child('emociones').push().set({
        'id': emocionId,
        'emotion': selectedEmotion!,
        'note': note,
        'date': now,
        'email': email,
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Emoción registrada con éxito.'),
        duration: Duration(seconds: 2),
      ),
    );

    setState(() {
      selectedEmotion = null;
      noteController.clear();
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      Navigator.pop(context);
    });
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Emoción')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Cómo te sentís hoy?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF003366),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: emotions.map((emoji) {
                  final isSelected = selectedEmotion == emoji;
                  return GestureDetector(
                    onTap: () => setState(() => selectedEmotion = emoji),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: isSelected
                          ? BoxDecoration(
                              border: Border.all(color: Colors.green, width: 2),
                              borderRadius: BorderRadius.circular(10),
                            )
                          : null,
                      child: Text(emoji, style: const TextStyle(fontSize: 30)),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '¿Querés escribir algo más?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF003366),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Escribí lo que quieras...',
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: saveEntry,
                icon: const Icon(Icons.save),
                label: const Text('Guardar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

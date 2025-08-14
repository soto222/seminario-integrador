import 'package:flutter/material.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';

class DiarioScreen extends StatefulWidget {
  const DiarioScreen({super.key});

  @override
  State<DiarioScreen> createState() => _DiarioScreenState();
}

class _DiarioScreenState extends State<DiarioScreen> {
  String backgroundColor = '#F0F4F8';
  String clima = '';
  final notaController = TextEditingController();
  final cartaFuturoController = TextEditingController();
  final cajaGritosController = TextEditingController();

  final List<Map<String, String>> colores = [
    {'color': '#FF6B6B', 'emocion': 'Enojado'},
    {'color': '#FFD93D', 'emocion': 'Feliz'},
    {'color': '#6BCB77', 'emocion': 'Tranquilo'},
    {'color': '#4D96FF', 'emocion': 'Triste'},
    {'color': '#9D4EDD', 'emocion': 'Ansioso'},
  ];

  final List<Map<String, String>> climas = [
    {'emoji': '🌞', 'descripcion': 'Día alegre'},
    {'emoji': '🌧️', 'descripcion': 'Día estresante'},
    {'emoji': '⛅', 'descripcion': 'Día tranquilo'},
    {'emoji': '❄️', 'descripcion': 'Día apagado'},
    {'emoji': '🌪️', 'descripcion': 'Día agitado'},
  ];

  Future<void> guardarEntrada() async {
    final uuid = Uuid(); // también arriba en el método
    final id = uuid.v4(); // genera un id único
    final db = await DatabaseHelper.instance.db;
    final fechaHoy = DateTime.now().toIso8601String();

    final sesion = await DatabaseHelper.instance.getSession();
    final email = sesion?['email'];

    if (email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ No hay usuario en sesión')),
      );
      return;
    }

    final entrada = {
      'id': id,
      'color': backgroundColor,
      'clima': clima,
      'nota': notaController.text.trim(),
      'cartaFuturo': cartaFuturoController.text.trim(),
      'cajaGritos': cajaGritosController.text.trim(),
      'fecha': fechaHoy,
      'email': email,
    };

    await db.insert('diario', entrada);
    await subirADiarioFirebase(id, entrada);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tu entrada fue registrada 💾')),
    );

    setState(() {
      backgroundColor = '#F0F4F8';
      clima = '';
      notaController.clear();
      cartaFuturoController.clear();
      cajaGritosController.clear();
    });
  }

  Future<void> subirADiarioFirebase(
    String id,
    Map<String, dynamic> entrada,
  ) async {
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity != ConnectivityResult.none) {
      final ref = FirebaseDatabase.instance.ref('diario/$id');
      await ref.set(entrada);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorFondo = Color(
      int.tryParse('0xFF${backgroundColor.substring(1)}') ?? 0xFFF0F4F8,
    );

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(title: const Text('Mi Diario Emocional')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🎨 ¿Cómo te sentís hoy?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: colores.map((mapa) {
                return GestureDetector(
                  onTap: () => setState(() => backgroundColor = mapa['color']!),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Color(
                        int.parse('0xFF${mapa['color']!.substring(1)}'),
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black12),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: colores.map((mapa) {
                return Text(
                  '⬤ = ${mapa['emocion']}',
                  style: TextStyle(
                    color: Color(
                      int.parse('0xFF${mapa['color']!.substring(1)}'),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text(
              '🌦️ ¿Cómo fue el clima emocional de tu día?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: climas.map((c) {
                final selected = clima == c['emoji'];
                return GestureDetector(
                  onTap: () => setState(() => clima = c['emoji']!),
                  child: Opacity(
                    opacity: selected ? 1 : 0.5,
                    child: Text(
                      c['emoji']!,
                      style: TextStyle(fontSize: selected ? 36 : 32),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (clima.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(
                  child: Text(
                    climas.firstWhere(
                      (e) => e['emoji'] == clima,
                    )['descripcion']!,
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            const Text('📝 Bloc de notas'),
            TextField(
              controller: notaController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Escribí lo que quieras...',
                border: OutlineInputBorder(),
                filled: true,
              ),
            ),
            const SizedBox(height: 16),
            const Text('📬 Carta al futuro'),
            TextField(
              controller: cartaFuturoController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Querido futuro yo...',
                border: OutlineInputBorder(),
                filled: true,
              ),
            ),
            const SizedBox(height: 16),
            const Text('📦 Caja de gritos'),
            TextField(
              controller: cajaGritosController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: '¡Escribí lo que quieras gritar al mundo!',
                border: OutlineInputBorder(),
                filled: true,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: guardarEntrada,
              icon: const Icon(Icons.save),
              label: const Text('Guardar entrada'),
            ),
          ],
        ),
      ),
    );
  }
}

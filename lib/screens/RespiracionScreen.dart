import 'package:flutter/material.dart';

class RespiracionScreen extends StatelessWidget {
  const RespiracionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final videos = [
      {
        'titulo': 'Respiración 4-7-8 para relajar',
        'url': 'https://www.youtube.com/watch?v=EGO5m_DBzF8',
      },
      {
        'titulo': 'Respiración consciente para la ansiedad',
        'url': 'https://www.youtube.com/watch?v=NI1Nmm1NfUc',
      },
      {
        'titulo': 'Ejercicio de respiración box breathing',
        'url': 'https://www.youtube.com/watch?v=FJJazKtH_9I',
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Ejercicios de Respiración')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Por qué hacer ejercicios de respiración?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'La respiración consciente puede ayudarte a reducir el estrés, regular tus emociones y mejorar tu salud mental en general. Probá algunos ejercicios guiados:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            const Text(
              'Videos Recomendados',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: videos.length,
                itemBuilder: (context, index) {
                  final video = videos[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.play_circle_fill),
                      title: Text(video['titulo']!),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/webview',
                          arguments: video['url'],
                        );
                      },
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

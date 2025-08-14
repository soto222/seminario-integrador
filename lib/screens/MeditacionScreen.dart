import 'package:flutter/material.dart';

class MeditacionScreen extends StatelessWidget {
  const MeditacionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final videos = [
      {
        'titulo': 'Meditación Guiada para Ansiedad',
        'url': 'https://www.youtube.com/watch?v=Fpiw2hH-dlc',
      },
      {
        'titulo': '10 minutos para calmar la mente',
        'url': 'https://www.youtube.com/watch?v=_lOpSbsm9y4',
      },
      {
        'titulo': 'Meditación para Dormir Profundamente',
        'url': 'https://www.youtube.com/watch?v=1vx8iUvfyCY',
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Meditación Guiada')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Por qué meditar?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'La meditación ayuda a reducir el estrés, mejora la concentración, y promueve el bienestar emocional. Aquí te dejamos algunas meditaciones guiadas que podés probar:',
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

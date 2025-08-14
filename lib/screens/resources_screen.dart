import 'package:flutter/material.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recursos')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16.0),
        itemCount: 3, // Tenemos 3 tarjetas ahora
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          if (index == 0) {
            return recursoCard(
              titulo: 'Meditación Guiada',
              descripcion:
                  'Escuchá sesiones de meditación para reducir el estrés.',
              ruta: '/meditacion',
              context: context,
            );
          } else if (index == 1) {
            return recursoCard(
              titulo: 'Ejercicios de Respiración',
              descripcion:
                  'Practicá técnicas para relajarte y calmar tu mente.',
              ruta: '/respiracion',
              context: context,
            );
          } else {
            return recursoCard(
              titulo: 'Medicamentos',
              descripcion:
                  'Llevá un registro de tu medicación diaria y recordatorios.',
              ruta: '/medicamentos',
              context: context,
            );
          }
        },
      ),
    );
  }

  Widget recursoCard({
    required String titulo,
    required String descripcion,
    required String ruta,
    required BuildContext context,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(descripcion),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, ruta);
                },
                child: const Text('Ver más'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

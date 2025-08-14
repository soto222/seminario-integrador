import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DetalleMedicamentoScreen extends StatelessWidget {
  const DetalleMedicamentoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final medicamento =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final String? fechaFinStr = medicamento['fechaFin'];
    final DateTime? fechaFin = fechaFinStr != null && fechaFinStr.isNotEmpty
        ? DateTime.tryParse(fechaFinStr)
        : null;
    final bool tratamientoFinalizado =
        fechaFin != null && DateTime.now().isAfter(fechaFin);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Medicamento')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '💊 Nombre: ${medicamento['nombre']}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text('🕒 Dosis: ${medicamento['dosis']}'),
            const SizedBox(height: 8),
            Text('🔁 Frecuencia: ${medicamento['frecuencia']}'),
            const SizedBox(height: 8),
            Text('📅 Fecha de inicio: ${medicamento['fecha']}'),
            if (fechaFin != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  '📅 Fecha de fin: ${DateFormat('yyyy-MM-dd').format(fechaFin)}',
                ),
              ),
            if (tratamientoFinalizado)
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text(
                  '⚠️ Tratamiento finalizado',
                  style: TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              '📝 Observaciones:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(medicamento['observaciones'] ?? 'Sin observaciones'),
          ],
        ),
      ),
    );
  }
}

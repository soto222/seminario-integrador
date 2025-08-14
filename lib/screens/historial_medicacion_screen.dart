import 'package:flutter/material.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class HistorialMedicacionScreen extends StatefulWidget {
  const HistorialMedicacionScreen({super.key});

  @override
  State<HistorialMedicacionScreen> createState() =>
      _HistorialMedicacionScreenState();
}

class _HistorialMedicacionScreenState extends State<HistorialMedicacionScreen> {
  List<Map<String, dynamic>> historial = [];

  @override
  void initState() {
    super.initState();
    _cargarHistorial();
  }

  Future<void> _cargarHistorial() async {
    final connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult != ConnectivityResult.none) {
      final ref = FirebaseDatabase.instance.ref('medicamentos');
      final snapshot = await ref.get();

      if (snapshot.exists && snapshot.value is Map) {
        final Map<String, dynamic> datos = Map<String, dynamic>.from(
          snapshot.value as Map,
        );

        final lista = datos.entries.map((e) {
          final val = Map<String, dynamic>.from(e.value);
          return {
            'nombre': val['nombre'],
            'dosis': val['dosis'],
            'frecuencia': val['frecuencia'],
            'observaciones': val['observaciones'],
            'fecha': val['fecha'],
          };
        }).toList();

        setState(() => historial = lista);
        return;
      }
    }

    // 🔐 OBTENER EMAIL DE SESIÓN
    final sesion = await DatabaseHelper.instance.getSession();
    final email = sesion?['email'];

    if (email != null) {
      final local = await DatabaseHelper.instance.getMedicamentos(email);
      setState(() => historial = local);
    } else {
      setState(() => historial = []);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Medicación')),
      body: historial.isEmpty
          ? const Center(child: Text('No hay registros cargados.'))
          : ListView.builder(
              itemCount: historial.length,
              itemBuilder: (context, index) {
                final med = historial[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(med['nombre'] ?? 'Sin nombre'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dosis: ${med['dosis']}'),
                        Text('Frecuencia: ${med['frecuencia']}'),
                        Text('Fecha: ${med['fecha']}'),
                        if ((med['observaciones']?.toString().isNotEmpty ??
                            false))
                          Text('Notas: ${med['observaciones']}'),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:moodi_app/helpers/notificaciones_helper.dart';
import 'package:intl/intl.dart';

class MedicamentosScreen extends StatefulWidget {
  const MedicamentosScreen({super.key});

  @override
  State<MedicamentosScreen> createState() => _MedicamentosScreenState();
}

class _MedicamentosScreenState extends State<MedicamentosScreen> {
  List<Map<String, dynamic>> medicamentos = [];
  String emailUsuario = '';

  @override
  void initState() {
    super.initState();
    cargarMedicamentos();
  }

  Future<void> cargarMedicamentos() async {
    final sesion = await DatabaseHelper.instance.getSession();
    final email = sesion?['email'];

    if (email != null) {
      emailUsuario = email;
      final datos = await DatabaseHelper.instance.getMedicamentos(email);
      setState(() {
        medicamentos = datos;
      });
    }
  }

  Future<void> sincronizarConFirebase() async {
    final db = await DatabaseHelper.instance.database;
    final data = await db.query('medicamentos');

    final DatabaseReference ref = FirebaseDatabase.instance.ref('medicamentos');

    for (var med in data) {
      await ref.child(med['id'].toString()).set(med);
    }
  }

  Future<void> eliminarMedicamento(String id, int notifId) async {
    final db = await DatabaseHelper.instance.db;
    await db.delete('medicamentos', where: 'id = ?', whereArgs: [id]);
    await NotificacionesHelper.cancelarNotificacion(notifId);
    cargarMedicamentos();
  }

  Future<void> registrarToma(String id) async {
    final db = await DatabaseHelper.instance.db;
    final hoy = DateTime.now().toIso8601String().split('T')[0];

    final yaTomado = await db.query(
      'historial_tomas',
      where: 'medicamento_id = ? AND fecha LIKE ? AND email = ?',
      whereArgs: [id, '$hoy%', emailUsuario],
    );

    if (yaTomado.isEmpty) {
      await db.insert('historial_tomas', {
        'medicamento_id': id,
        'fecha': DateTime.now().toIso8601String(),
        'email': emailUsuario,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Medicamento marcado como tomado.')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ Ya fue marcado como tomado hoy.')),
        );
      }
    }
  }

  Future<bool> fueTomadoHoy(String medicamentoId) async {
    final db = await DatabaseHelper.instance.db;
    final hoy = DateTime.now().toIso8601String().split('T')[0];

    final result = await db.query(
      'historial_tomas',
      where: 'medicamento_id = ? AND fecha LIKE ? AND email = ?',
      whereArgs: [medicamentoId, '$hoy%', emailUsuario],
    );

    return result.isNotEmpty;
  }

  void mostrarHistorial(Map<String, dynamic> med) async {
    final db = await DatabaseHelper.instance.db;
    final tomas = await db.query(
      'historial_tomas',
      where: 'medicamento_id = ?',
      whereArgs: [med['id']],
      orderBy: 'fecha DESC',
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Historial de ${med['nombre']}'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: tomas.map((Map<String, dynamic> e) {
              final fecha = DateTime.parse(e['fecha']);
              return Text(
                '📅 ${DateFormat.yMMMd().format(fecha)}\n'
                '🕓 ${DateFormat.Hm().format(fecha)}\n'
                '💊 ${med['dosis']}',
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicamentos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: sincronizarConFirebase,
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.15,
                child: Lottie.asset(
                  'assets/lottie/empty-meds.json',
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                  repeat: true,
                ),
              ),
            ),
          ),
          medicamentos.isEmpty
              ? Center(child: Lottie.asset('assets/lottie/empty-meds.json'))
              : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListView.builder(
                    itemCount: medicamentos.length,
                    itemBuilder: (context, index) {
                      final med = medicamentos[index];
                      return FutureBuilder<bool>(
                        future: fueTomadoHoy(med['id']),
                        builder: (context, snapshot) {
                          final tomado = snapshot.data ?? false;

                          final DateTime fechaInicio = DateTime.parse(
                            med['fechaInicio'],
                          );
                          final String? fechaFinStr = med['fechaFin'];
                          final String frecuenciaTexto = med['frecuencia'];
                          final List<String> partes = frecuenciaTexto.split(
                            ' ',
                          );
                          final int cantidad = int.tryParse(partes[1]) ?? 1;
                          final Duration intervalo =
                              frecuenciaTexto.contains('horas')
                              ? Duration(hours: cantidad)
                              : Duration(days: cantidad);

                          final now = DateTime.now();
                          DateTime proximaToma = fechaInicio;
                          while (proximaToma.isBefore(now)) {
                            proximaToma = proximaToma.add(intervalo);
                          }

                          final Duration restante = proximaToma.difference(now);

                          return Card(
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              title: Text('${med['nombre']} - ${med['dosis']}'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Inicio: ${med['fechaInicio']}${fechaFinStr != null ? ' - Fin: $fechaFinStr' : ''}',
                                  ),
                                  Text('${med['frecuencia']}'),
                                  Text(
                                    tomado
                                        ? '✅ Tomado hoy'
                                        : '❗No tomado hoy, faltan ${restante.inHours}h ${restante.inMinutes.remainder(60)}min',
                                    style: TextStyle(
                                      color: tomado ? Colors.green : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'eliminar') {
                                    eliminarMedicamento(
                                      med['id'],
                                      med['id'].hashCode,
                                    );
                                  } else if (value == 'tome') {
                                    registrarToma(med['id']);
                                  } else if (value == 'historial') {
                                    mostrarHistorial(med);
                                  }
                                },
                                itemBuilder: (context) => [
                                  if (!tomado)
                                    const PopupMenuItem(
                                      value: 'tome',
                                      child: Text('Tomé la dosis'),
                                    ),
                                  const PopupMenuItem(
                                    value: 'historial',
                                    child: Text('Ver historial'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'eliminar',
                                    child: Text('Eliminar'),
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/detalle_medicamento',
                                  arguments: {
                                    'nombre': med['nombre'],
                                    'dosis': med['dosis'],
                                    'frecuencia': med['frecuencia'],
                                    'observaciones': med['observaciones'],
                                    'fecha': med['fechaInicio'],
                                    'fechaFin': med['fechaFin'],
                                  },
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/agregar_medicamento',
          ).then((_) => cargarMedicamentos());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

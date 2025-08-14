import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:moodi_app/helpers/notificaciones_helper.dart';

class AgregarMedicamentoScreen extends StatefulWidget {
  const AgregarMedicamentoScreen({super.key});

  @override
  State<AgregarMedicamentoScreen> createState() =>
      _AgregarMedicamentoScreenState();
}

class _AgregarMedicamentoScreenState extends State<AgregarMedicamentoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _observacionesController = TextEditingController();
  DateTime? _fechaSeleccionada;
  DateTime? _fechaFin;
  TimeOfDay? _horaSeleccionada;

  // Variables nuevas para los selects
  String dosisSeleccionada = '1 dosis';
  int frecuenciaNumero = 8;
  String frecuenciaUnidad = 'horas';

  Future<void> _guardarMedicamento() async {
    if (_formKey.currentState!.validate() &&
        _fechaSeleccionada != null &&
        _horaSeleccionada != null) {
      final id = Uuid().v4();
      final frecuencia = 'Cada $frecuenciaNumero $frecuenciaUnidad';

      final fechaHora = DateTime(
        _fechaSeleccionada!.year,
        _fechaSeleccionada!.month,
        _fechaSeleccionada!.day,
        _horaSeleccionada!.hour,
        _horaSeleccionada!.minute,
      );

      final db = await DatabaseHelper.instance.db;
      final sesion = await DatabaseHelper.instance.getSession();
      final email = sesion?['email'];

      if (email == null) {
        debugPrint('❌ No se pudo obtener el email de la sesión');
        return;
      }

      final data = {
        'id': id,
        'nombre': _nombreController.text,
        'dosis': dosisSeleccionada,
        'frecuencia': frecuencia,
        'observaciones': _observacionesController.text,
        'fechaInicio': fechaHora.toIso8601String(),
        'fechaFin': _fechaFin?.toIso8601String(),
        'email': email,
      };

      try {
        final resultado = await db.insert('medicamentos', data);
        debugPrint('✅ Medicamento guardado en SQLite con ID: $resultado');
      } catch (e) {
        debugPrint('❌ Error al guardar en SQLite: $e');
      }

      try {
        await FirebaseFirestore.instance
            .collection('medicamentos')
            .doc(id)
            .set(data);
        debugPrint('✅ Medicamento guardado en Firebase');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Guardado en Firebase')),
          );
        }
      } catch (e) {
        debugPrint('❌ Error al guardar en Firebase: $e');
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('❌ Error en Firebase: $e')));
        }
      }

      await NotificacionesHelper.programarNotificacion(
        id: id.hashCode,
        titulo: 'Recordatorio de Medicación',
        cuerpo:
            'Es hora de tomar $dosisSeleccionada de ${_nombreController.text}',
        inicio: fechaHora,
        intervalo: Duration(
          hours: frecuenciaUnidad == 'horas'
              ? frecuenciaNumero
              : frecuenciaNumero * 24,
        ),
      );

      Navigator.pop(context);
    }
  }

  Future<void> _seleccionarFecha(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _fechaSeleccionada = picked;
      });
    }
  }

  Future<void> _seleccionarFechaFin(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _fechaFin = picked;
      });
    }
  }

  Future<void> _seleccionarHora(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _horaSeleccionada = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar Medicamento')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del medicamento',
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Ingrese un nombre' : null,
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: dosisSeleccionada,
                  decoration: const InputDecoration(labelText: 'Dosis'),
                  items: List.generate(10, (i) => '${i + 1} dosis')
                      .map(
                        (dosis) =>
                            DropdownMenuItem(value: dosis, child: Text(dosis)),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      dosisSeleccionada = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: frecuenciaNumero,
                        decoration: const InputDecoration(labelText: 'Cada'),
                        items: List.generate(24, (i) => i + 1)
                            .map(
                              (num) => DropdownMenuItem(
                                value: num,
                                child: Text('$num'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            frecuenciaNumero = value!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: frecuenciaUnidad,
                        decoration: const InputDecoration(labelText: 'Unidad'),
                        items: ['horas', 'días']
                            .map(
                              (unidad) => DropdownMenuItem(
                                value: unidad,
                                child: Text(unidad),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            frecuenciaUnidad = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _observacionesController,
                  decoration: const InputDecoration(labelText: 'Observaciones'),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _fechaSeleccionada == null
                            ? 'Seleccione una fecha'
                            : 'Fecha: ${_fechaSeleccionada!.toLocal().toString().split(" ")[0]}',
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _seleccionarFecha(context),
                      child: const Text('Elegir Fecha'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _fechaFin == null
                            ? 'Seleccione una fecha de fin'
                            : 'Fin: ${_fechaFin!.toLocal().toString().split(" ")[0]}',
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _seleccionarFechaFin(context),
                      child: const Text('Elegir Fecha de Fin'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _horaSeleccionada == null
                            ? 'Seleccione una hora'
                            : 'Hora: ${_horaSeleccionada!.format(context)}',
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _seleccionarHora(context),
                      child: const Text('Elegir Hora'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _guardarMedicamento,
                  child: const Text('Guardar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:intl/intl.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final nombreController = TextEditingController();
  final apellidoController = TextEditingController();
  final apodoController = TextEditingController();
  final telefonoController = TextEditingController();
  DateTime? fechaNacimiento;
  String emailUsuario = '';

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final db = await DatabaseHelper.instance.db;
    final sesion = await DatabaseHelper.instance.getSession();
    final email = sesion?['email'];
    print('📧 Sesión actual: $email');

    if (email != null) {
      setState(() {
        emailUsuario = email;
      });

      final result = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );

      print('🧠 Resultado usuario: $result');

      if (result.isNotEmpty) {
        final usuario = result.first;
        nombreController.text = usuario['nombre']?.toString() ?? '';
        apellidoController.text = usuario['apellido']?.toString() ?? '';
        apodoController.text = usuario['apodo']?.toString() ?? '';
        telefonoController.text = usuario['telefono']?.toString() ?? '';

        final fechaStr = usuario['fechaNacimiento']?.toString();
        print('📅 Fecha nacimiento cruda: $fechaStr');

        if (fechaStr != null && fechaStr.isNotEmpty) {
          fechaNacimiento = DateTime.tryParse(fechaStr);
        }
      }
    }
  }

  Future<void> seleccionarFechaNacimiento() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: fechaNacimiento ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('es'),
    );
    if (picked != null) {
      setState(() {
        fechaNacimiento = picked;
      });
    }
  }

  Future<void> guardarCambios() async {
    if (nombreController.text.trim().isEmpty || fechaNacimiento == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Completá todos los campos')),
      );
      return;
    }

    final edad =
        DateTime.now().year -
        fechaNacimiento!.year -
        ((DateTime.now().month < fechaNacimiento!.month ||
                (DateTime.now().month == fechaNacimiento!.month &&
                    DateTime.now().day < fechaNacimiento!.day))
            ? 1
            : 0);

    final db = await DatabaseHelper.instance.db;
    final sesion = await DatabaseHelper.instance.getSession();
    final email = sesion?['email'];

    if (email == null) return;

    await db.update(
      'users',
      {
        'nombre': nombreController.text.trim(),
        'apellido': apellidoController.text.trim(),
        'apodo': apodoController.text.trim(),
        'telefono': telefonoController.text.trim(),
        'edad': edad, // ✅ Como INTEGER, no string
        'fechaNacimiento': fechaNacimiento!
            .toIso8601String(), // ✅ En formato ISO
      },
      where: 'email = ?',
      whereArgs: [email],
    );

    await sincronizarPerfilConFirebase(email, {
      'nombre': nombreController.text.trim(),
      'apellido': apellidoController.text.trim(),
      'apodo': apodoController.text.trim(),
      'telefono': telefonoController.text.trim(),
      'edad': edad,
      'fechaNacimiento': fechaNacimiento!.toIso8601String(),
      'email': email,
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('✅ Cambios guardados')));
  }

  Future<void> sincronizarPerfilConFirebase(
    String email,
    Map<String, dynamic> datos,
  ) async {
    final safeEmail = email.replaceAll('.', '_');
    final ref = FirebaseDatabase.instance.ref('usuarios/$safeEmail');
    await ref.set(datos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Correo: $emailUsuario',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: nombreController,
            decoration: const InputDecoration(labelText: 'Nombre'),
          ),
          TextField(
            controller: apellidoController,
            decoration: const InputDecoration(labelText: 'Apellido'),
          ),
          TextField(
            controller: apodoController,
            decoration: const InputDecoration(labelText: 'Apodo'),
          ),
          TextField(
            controller: telefonoController,
            decoration: const InputDecoration(labelText: 'Teléfono'),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: seleccionarFechaNacimiento,
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Fecha de nacimiento',
                border: OutlineInputBorder(),
              ),
              child: Text(
                fechaNacimiento != null
                    ? DateFormat('dd/MM/yyyy').format(fechaNacimiento!)
                    : 'Seleccioná tu fecha',
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: guardarCambios,
            icon: const Icon(Icons.save),
            label: const Text('Guardar Cambios'),
          ),
        ],
      ),
    );
  }
}

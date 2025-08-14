import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:moodi_app/database/database_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final formKey = GlobalKey<FormState>();

  final Map<String, String> form = {
    'nombre': '',
    'apellido': '',
    'email': '',
    'apodo': '',
    'telefono': '',
    'contactoEmergencia': '',
    'genero': '',
    'edad': '',
    'contrasena': '',
    'fechaNacimiento': '',
  };

  DateTime? fechaNacimiento;

  Future<void> handleRegister(BuildContext context) async {
    if (!formKey.currentState!.validate() || fechaNacimiento == null) return;
    formKey.currentState!.save();

    final edad =
        DateTime.now().year -
        fechaNacimiento!.year -
        ((DateTime.now().month < fechaNacimiento!.month ||
                (DateTime.now().month == fechaNacimiento!.month &&
                    DateTime.now().day < fechaNacimiento!.day))
            ? 1
            : 0);

    form['edad'] = edad.toString();
    form['fechaNacimiento'] = fechaNacimiento!.toIso8601String();

    final db = await DatabaseHelper.instance.db;

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: form['email']!,
            password: form['contrasena']!,
          );

      final uid = credential.user?.uid ?? '';

      final userData = {
        'nombre': form['nombre'],
        'apellido': form['apellido'],
        'email': form['email'],
        'apodo': form['apodo'],
        'telefono': form['telefono'],
        'contactoEmergencia': form['contactoEmergencia'],
        'genero': form['genero'],
        'edad': int.parse(form['edad']!),
        'contrasena': form['contrasena'],
        'fechaNacimiento': form['fechaNacimiento'],
        'uid': uid, // 👈 esto es lo nuevo
      };

      await db.insert('users', userData);
      await db.delete('sesion');
      await db.insert('sesion', {'email': form['email']});

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('🎉 Registro exitoso')));
      Navigator.pushReplacementNamed(context, '/welcome');
    } on FirebaseAuthException catch (e) {
      String msg = 'Error desconocido';
      if (e.code == 'email-already-in-use') {
        msg = '⚠️ Este correo ya está registrado';
      } else if (e.code == 'invalid-email') {
        msg = 'Correo inválido';
      } else if (e.code == 'weak-password') {
        msg = 'Contraseña débil (mínimo 6 caracteres)';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al registrar: $e')));
    }
  }

  Future<void> seleccionarFechaNacimiento() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        fechaNacimiento = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrarse')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              campoTexto('Nombre', 'nombre'),
              campoTexto('Apellido', 'apellido'),
              campoTexto('Email', 'email', tipo: TextInputType.emailAddress),
              campoTexto('Apodo', 'apodo'),
              campoTexto('Teléfono', 'telefono'),
              campoTexto('Contacto de emergencia', 'contactoEmergencia'),
              campoGenero(),
              campoFechaNacimiento(),
              campoTexto('Contraseña', 'contrasena', ocultar: true),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => handleRegister(context),
                child: const Text('Registrarse'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget campoTexto(
    String label,
    String campo, {
    TextInputType tipo = TextInputType.text,
    bool ocultar = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        keyboardType: tipo,
        obscureText: ocultar,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (val) =>
            (val == null || val.isEmpty) ? 'Campo requerido' : null,
        onSaved: (val) => form[campo] = val!,
      ),
    );
  }

  Widget campoFechaNacimiento() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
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
    );
  }

  Widget campoGenero() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        decoration: const InputDecoration(
          labelText: 'Género',
          border: OutlineInputBorder(),
        ),
        value: form['genero']!.isNotEmpty ? form['genero'] : null,
        items: const [
          DropdownMenuItem(value: 'Masculino', child: Text('Masculino')),
          DropdownMenuItem(value: 'Femenino', child: Text('Femenino')),
          DropdownMenuItem(
            value: 'Sin especificar',
            child: Text('Sin especificar'),
          ),
        ],
        onChanged: (value) {
          setState(() {
            form['genero'] = value!;
          });
        },
        validator: (value) =>
            value == null || value.isEmpty ? 'Seleccioná una opción' : null,
      ),
    );
  }
}

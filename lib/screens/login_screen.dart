import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  bool error = false;

  Future<void> handleLogin() async {
    final email = emailController.text.trim();
    final password = passController.text.trim();
    final connectivity = await Connectivity().checkConnectivity();

    if (connectivity != ConnectivityResult.none) {
      // 🟢 Con Internet - Firebase Auth
      try {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);

        // Guardar en SQLite
        final db = await DatabaseHelper.instance.db;
        await db.delete('sesion');
        await db.insert('sesion', {'email': email});
        print("📧 Email guardado en sesión: $email");

        final userExists = await db.query(
          'users',
          where: 'email = ?',
          whereArgs: [email],
        );

        if (userExists.isEmpty) {
          await db.insert('users', {
            'nombre': '',
            'apellido': '',
            'email': email,
            'apodo': '',
            'telefono': '',
            'contactoEmergencia': '',
            'genero': '',
            'edad': '',
            'contrasena': password,
          });
        }

        // 🔽 SINCRONIZAR Firebase ➡️ SQLite
        final emocionesRef = FirebaseDatabase.instance.ref('emociones');
        final emocionesSnapshot = await emocionesRef.get();
        if (emocionesSnapshot.exists && emocionesSnapshot.value != null) {
          final data = Map<String, dynamic>.from(
            emocionesSnapshot.value as Map,
          );
          for (final entry in data.entries) {
            final emocion = Map<String, dynamic>.from(entry.value);
            final existe = await db.query(
              'emociones',
              where: 'id = ?',
              whereArgs: [emocion['id']],
            );
            if (existe.isEmpty) {
              await db.insert('emociones', {
                'id': emocion['id'],
                'emotion': emocion['emotion'],
                'note': emocion['note'],
                'date': emocion['date'],
                'email': emocion['email'],
                'sincronizado': 1,
              });
            }
          }
        }

        final diarioRef = FirebaseDatabase.instance.ref('diario');
        final diarioSnapshot = await diarioRef.get();
        if (diarioSnapshot.exists && diarioSnapshot.value != null) {
          final data = Map<String, dynamic>.from(diarioSnapshot.value as Map);
          for (final entry in data.entries) {
            final diario = Map<String, dynamic>.from(entry.value);
            final existe = await db.query(
              'diario',
              where: 'id = ?',
              whereArgs: [entry.key],
            );
            if (existe.isEmpty) {
              await db.insert('diario', {
                'id': entry.key,
                'color': diario['color'],
                'clima': diario['clima'],
                'nota': diario['nota'],
                'cartaFuturo': diario['cartaFuturo'],
                'cajaGritos': diario['cajaGritos'],
                'fecha': diario['fecha'],
                'email': diario['email'],
                'sincronizado': 1,
              });
            }
          }
        }

        // ✅ Finalmente navegar
        Navigator.pushReplacementNamed(context, '/welcome');
      } catch (e) {
        setState(() => error = true);

        if (e is FirebaseAuthException) {
          final msg = e.message?.toLowerCase() ?? '';

          if (e.code == 'user-not-found' ||
              msg.contains('user record') ||
              msg.contains('no user') ||
              msg.contains('credential is incorrect') ||
              msg.contains('malformed')) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'El usuario no está registrado. Tocá en Registrarse abajo.',
                ),
              ),
            );
          } else if (e.code == 'invalid-credential' ||
              msg.contains('invalid credential') ||
              msg.contains('wrong password')) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Correo o contraseña incorrectos.')),
            );
          } else {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Error: ${e.message}')));
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error desconocido al iniciar sesión.'),
            ),
          );
        }
      }
    }
  }

  Future<void> iniciarSesionConGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      final email = userCredential.user?.email ?? '';
      final nombre = userCredential.user?.displayName ?? '';
      final db = await DatabaseHelper.instance.db;

      // Guardar sesión
      await db.delete('sesion');
      await db.insert('sesion', {'email': email});

      // Verificar si ya existe en SQLite
      final existe = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (existe.isEmpty) {
        // Auto-registro con datos mínimos de Google
        await db.insert('users', {
          'nombre': nombre,
          'apellido': '',
          'email': email,
          'apodo': '',
          'telefono': '',
          'contactoEmergencia': '',
          'genero': '',
          'edad': null,
          'contrasena': '',
        });
      }

      // Navegar a la app
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/welcome', (route) => false);
    } catch (e) {
      print('❌ Error con Google: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al iniciar sesión con Google')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            'assets/fondo-login.jpg',
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,
          ),
          Container(color: Colors.white.withOpacity(0.85)),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Iniciar Sesión',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.2),
                  const SizedBox(height: 30),
                  TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'Correo electrónico',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          errorText: error ? '' : null,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 800.ms)
                      .slideY(begin: 0.1, delay: 300.ms),
                  const SizedBox(height: 16),
                  TextField(
                        controller: passController,
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: 'Contraseña',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          errorText: error ? '' : null,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 800.ms)
                      .slideY(begin: 0.1, delay: 500.ms),
                  const SizedBox(height: 20),
                  SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4A90E2),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Entrar',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 800.ms)
                      .slideY(begin: 0.1, delay: 700.ms),
                  const SizedBox(height: 10),

                  SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.login),
                          label: const Text('Iniciar sesión con Google'),
                          onPressed: iniciarSesionConGoogle,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            elevation: 2,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.grey),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 800.ms)
                      .slideY(begin: 0.1, delay: 750.ms),

                  const SizedBox(height: 16),
                  GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/register'),
                        child: const Text(
                          '¿Primera vez? Registrarse',
                          style: TextStyle(color: Color(0xFF4A90E2)),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 800.ms)
                      .slideY(begin: 0.1, delay: 800.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

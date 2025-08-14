import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:firebase_auth/firebase_auth.dart';

class CustomDrawer extends StatefulWidget {
  final Function onLogout;
  const CustomDrawer({Key? key, required this.onLogout}) : super(key: key);

  @override
  _CustomDrawerState createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  String nombreUsuario = 'Usuario';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    cargarNombre();
  }

  Future<void> cargarNombre() async {
    final db = await openDatabase(p.join(await getDatabasesPath(), 'moodi.db'));
    final session = await db.rawQuery('SELECT email FROM sesion LIMIT 1');
    if (session.isNotEmpty) {
      final email = session.first['email'];
      final result = await db.rawQuery(
        'SELECT nombre FROM users WHERE email = ?',
        [email],
      );
      if (result.isNotEmpty) {
        setState(() {
          nombreUsuario = result.first['nombre']?.toString() ?? 'Usuario';
        });
      }
    }
  }

  Future<void> cerrarSesion() async {
    final db = await openDatabase(p.join(await getDatabasesPath(), 'moodi.db'));

    // ✅ Cerrar sesión de Firebase si está activo
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      // Si falla igual seguimos
    }

    // ✅ Borrar sesión local
    await db.delete('sesion');

    // ✅ Ejecutar lógica externa (volver al login)
    widget.onLogout();
  }

  void confirmarLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cerrar sesión'),
        content: Text('¿Estás seguro que querés cerrar sesión?'),
        actions: [
          TextButton(
            child: Text('Cancelar'),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: Text('Sí'),
            onPressed: () {
              Navigator.pop(context);
              cerrarSesion();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF4A90E2)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: AssetImage('assets/profile-placeholder.png'),
                ),
                SizedBox(height: 10),
                Text(
                  'Hola, $nombreUsuario',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                _buildItem(Icons.home, 'Inicio', '/welcome'),
                _buildItem(Icons.edit_note, 'Diario emocional', '/diario'),
                _buildItem(Icons.emoji_emotions, 'Emociones', '/emociones'),
                _buildItem(Icons.calendar_today, 'Calendario', '/calendario'),
                _buildItem(Icons.check_circle, 'Desafíos', '/desafios'),
                _buildItem(
                  Icons.history,
                  'Historial de desafíos',
                  '/historial_desafios',
                ),
                _buildItem(
                  Icons.history_edu,
                  'Historial emocional',
                  '/historial_emociones',
                ),
                _buildItem(
                  Icons.book,
                  'Historial del diario',
                  '/historial_diario',
                ),
                _buildItem(Icons.chat, 'Chat con Moodi', '/chat'),
                _buildItem(Icons.local_library, 'Recursos', '/recursos'),
                _buildItem(Icons.phone, 'Líneas de ayuda', '/lineas'),
                _buildItem(Icons.person, 'Mi perfil', '/perfil'),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('Cerrar sesión'),
            onTap: confirmarLogout,
          ),
        ],
      ),
    );
  }

  ListTile _buildItem(IconData icon, String title, String route) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pushNamed(context, route);
      },
    );
  }
}

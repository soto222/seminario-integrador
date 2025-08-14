import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:moodi_app/database/database_helper.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';

class CalendarScreen extends StatefulWidget {
  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  Map<String, List<String>> _events = {};
  TextEditingController _eventController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _sincronizarYcargarEventos();
  }

  Future<void> _sincronizarYcargarEventos() async {
    final db = await DatabaseHelper.instance.database;

    // Asegurar tabla
    await db.execute('''
      CREATE TABLE IF NOT EXISTS calendario (
        id TEXT PRIMARY KEY,
        titulo TEXT,
        fecha TEXT,
        descripcion TEXT
      );
    ''');

    final conectividad = await Connectivity().checkConnectivity();
    if (conectividad != ConnectivityResult.none) {
      await _descargarEventosDesdeFirebase(db);
    }

    await _loadEvents();
  }

  Future<void> _loadEvents() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('calendario');

    Map<String, List<String>> loaded = {};
    for (var map in maps) {
      String fecha = map['fecha'];
      String descripcion = map['descripcion'];
      if (!loaded.containsKey(fecha)) {
        loaded[fecha] = [];
      }
      loaded[fecha]!.add(descripcion);
    }

    setState(() {
      _events = loaded;
    });
  }

  Future<void> _addEvent() async {
    final db = await DatabaseHelper.instance.database;
    String dateStr = _selectedDate.toIso8601String().split('T')[0];
    String descripcion = _eventController.text.trim();
    if (descripcion.isEmpty) return;

    final id = DateTime.now().millisecondsSinceEpoch.toString();

    await db.insert('calendario', {
      'id': id,
      'titulo': 'Evento',
      'fecha': dateStr,
      'descripcion': descripcion,
    });

    final conectividad = await Connectivity().checkConnectivity();
    if (conectividad != ConnectivityResult.none) {
      final ref = FirebaseDatabase.instance.ref('eventos');
      await ref.push().set({
        'id': id,
        'titulo': 'Evento',
        'fecha': dateStr,
        'descripcion': descripcion,
      });
    }

    _eventController.clear();
    Navigator.pop(context);
    _loadEvents();
  }

  Future<void> _descargarEventosDesdeFirebase(Database db) async {
    final ref = FirebaseDatabase.instance.ref('eventos');
    final snapshot = await ref.get();

    if (snapshot.exists && snapshot.value != null) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);

      for (final entry in data.entries) {
        final evento = Map<String, dynamic>.from(entry.value);

        final existe = await db.query(
          'calendario',
          where: 'id = ?',
          whereArgs: [evento['id']],
        );

        if (existe.isEmpty) {
          await db.insert('calendario', {
            'id': evento['id'],
            'titulo': evento['titulo'],
            'fecha': evento['fecha'],
            'descripcion': evento['descripcion'],
          });
        }
      }
    }
  }

  List<String> _getEventsForDay(DateTime date) {
    String dateStr = date.toIso8601String().split('T')[0];
    return _events[dateStr] ?? [];
  }

  void _showAddEventDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          'Agregar evento para ${_selectedDate.toIso8601String().split('T')[0]}',
        ),
        content: TextField(
          controller: _eventController,
          decoration: InputDecoration(hintText: 'Escribe tu evento'),
        ),
        actions: [
          TextButton(onPressed: _addEvent, child: Text('Guardar')),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Calendario de Actividades')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TableCalendar(
              focusedDay: _selectedDate,
              firstDay: DateTime.utc(2020),
              lastDay: DateTime.utc(2030),
              selectedDayPredicate: (day) => isSameDay(day, _selectedDate),
              onDaySelected: (selectedDay, _) {
                setState(() {
                  _selectedDate = selectedDay;
                });
                _showAddEventDialog();
              },
              eventLoader: _getEventsForDay,
            ),
            const SizedBox(height: 20),
            Text(
              'Eventos para ${_selectedDate.toIso8601String().split('T')[0]}:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ..._getEventsForDay(
              _selectedDate,
            ).map((e) => ListTile(title: Text('• $e'))),
          ],
        ),
      ),
    );
  }
}

import 'package:sqflite/sqflite.dart';
import 'package:firebase_database/firebase_database.dart';

/// 🔼 Subir emociones no sincronizadas desde SQLite a Firebase
Future<void> subirEmocionesNoSincronizadas(Database db) async {
  final ref = FirebaseDatabase.instance.ref('emociones');

  final emocionesLocales = await db.query(
    'emociones',
    where: 'sincronizado = ?',
    whereArgs: [0],
  );

  for (final emocion in emocionesLocales) {
    final nuevaRef = ref.push();
    await nuevaRef.set({
      'id': emocion['id'],
      'emotion': emocion['emotion'],
      'note': emocion['note'],
      'date': emocion['date'],
      'email': emocion['email'],
    });

    await db.update(
      'emociones',
      {'sincronizado': 1},
      where: 'id = ?',
      whereArgs: [emocion['id']],
    );
  }
}

/// 🔽 Bajar todas las emociones desde Firebase a SQLite si no existen
Future<void> bajarEmocionesDesdeFirebase(Database db) async {
  final ref = FirebaseDatabase.instance.ref('emociones');
  final snapshot = await ref.get();

  if (snapshot.exists && snapshot.value != null) {
    final data = Map<String, dynamic>.from(snapshot.value as Map);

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
}

/// 🔼 Subir diario no sincronizado desde SQLite a Firebase
Future<void> subirDiarioNoSincronizado(Database db) async {
  final ref = FirebaseDatabase.instance.ref('diario');

  final diariosLocales = await db.query(
    'diario',
    where: 'sincronizado = ?',
    whereArgs: [0],
  );

  for (final entrada in diariosLocales) {
    final nuevaRef = ref.push();
    await nuevaRef.set({
      'id': entrada['id'],
      'color': entrada['color'],
      'clima': entrada['clima'],
      'nota': entrada['nota'],
      'cartaFuturo': entrada['cartaFuturo'],
      'cajaGritos': entrada['cajaGritos'],
      'fecha': entrada['fecha'],
      'email': entrada['email'],
    });

    await db.update(
      'diario',
      {'sincronizado': 1},
      where: 'id = ?',
      whereArgs: [entrada['id']],
    );
  }
}

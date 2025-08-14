import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;

class NotificacionesHelper {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> inicializar() async {
    tzdata.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(initSettings);
  }

  static Future<void> programarNotificacion({
    required int id,
    required String titulo,
    required String cuerpo,
    required DateTime inicio,
    required Duration intervalo,
  }) async {
    await _plugin.zonedSchedule(
      id,
      titulo,
      cuerpo,
      tz.TZDateTime.from(inicio, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'meds_channel',
          'Medicamentos',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'recordatorio',
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle, // 👈 ESTO AGREGA
    );
  }

  static Future<void> cancelarNotificacion(int id) async {
    await _plugin.cancel(id);
  }
}

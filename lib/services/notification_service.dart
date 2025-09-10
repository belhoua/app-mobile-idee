import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'dart:math';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings = 
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings iosSettings = 
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(settings);
  }

  Future<void> scheduleDailyReminder() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'daily_reminder',
      'Rappels quotidiens',
      channelDescription: 'Rappels pour générer des idées créatives',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF6200EE),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Programmer une notification quotidienne à 9h du matin
    await _notifications.zonedSchedule(
      0,
      '💡 Temps de créer !',
      'Générez une nouvelle idée créative aujourd\'hui',
      _nextInstanceOfNineAM(),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: 
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  tz.TZDateTime _nextInstanceOfNineAM() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9);
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    return scheduledDate;
  }

  Future<void> showMotivationalNotification() async {
    final List<String> motivationalMessages = [
      '💡 Une nouvelle idée vous attend !',
      '🚀 C\'est le moment de créer quelque chose d\'incroyable !',
      '✨ Votre créativité n\'a pas de limites !',
      '🎯 Une idée brillante peut changer le monde !',
      '🌟 Explorez de nouvelles possibilités aujourd\'hui !',
    ];

    final random = Random();
    final message = motivationalMessages[random.nextInt(motivationalMessages.length)];

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'motivational',
      'Notifications motivantes',
      channelDescription: 'Messages d\'encouragement pour la créativité',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      random.nextInt(1000),
      '💡 Idée du jour',
      message,
      details,
    );
  }

  Future<void> scheduleRandomReminders() async {
    // Programmer des rappels aléatoires pendant la journée
    final times = [10, 14, 16, 20]; // 10h, 14h, 16h, 20h
    
    for (int i = 0; i < times.length; i++) {
      final hour = times[i];
      final now = tz.TZDateTime.now(tz.local);
      tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
      
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notifications.zonedSchedule(
        i + 1,
        '💡 Pause créative',
        'Prenez une pause et générez une idée !',
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'creative_reminder',
            'Rappels créatifs',
            channelDescription: 'Rappels pour stimuler la créativité',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: 
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }
} 
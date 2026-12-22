import 'dart:io';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'dart:developer';

class AnalyticsService {

  static Future<void> equipmentBorrowed(String itemId) async {
    if (!Platform.isAndroid) return;

    try {
      await FirebaseAnalytics.instance.logEvent( //Access firebird analytics and records custom event
        name: 'equipment_borrowed',
        parameters: {
          'equipment_id': itemId, //which item was borrowed or returned
        },
      );
    } catch (e) {
      log('Error recording borrowing event: $e');
    }
  }

  static Future<void> equipmentReturned(String itemId) async {
    if (!Platform.isAndroid) return;

    try {
      await FirebaseAnalytics.instance.logEvent(
        name: 'equipment_returned',
        parameters: {
          'equipment_id': itemId,
        },
      );
    } catch (e) {
      log('Error recording return event: $e');
    }
  }
}
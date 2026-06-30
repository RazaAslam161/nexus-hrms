import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/holiday_entity.dart';

class HolidayRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _holidaysRef => _firestore.collection('holidays');

  /// Streams holidays, ordered by date ascending (upcoming first).
  /// We fetch all to let the UI filter out past holidays if desired,
  /// or we can just stream >= today.
  Stream<List<HolidayEntity>> watchUpcomingHolidays() {
    // Only fetch holidays from today onwards to keep the list clean
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    return _holidaysRef
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .orderBy('date', descending: false) // Closest upcoming first
        .limit(50)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map(HolidayEntity.fromFirestore).toList();
        });
  }

  /// Creates a new holiday.
  Future<void> createHoliday({
    required String name,
    required DateTime date,
  }) async {
    final newHoliday = HolidayEntity(id: '', name: name.trim(), date: date);

    await _holidaysRef.add(newHoliday.toFirestore());
  }

  /// Permanently deletes a holiday.
  Future<void> deleteHoliday(String id) async {
    await _holidaysRef.doc(id).delete();
  }
}

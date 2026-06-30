import 'package:cloud_firestore/cloud_firestore.dart';

class HolidayEntity {
  final String id;
  final String name;
  final DateTime date;

  const HolidayEntity({
    required this.id,
    required this.name,
    required this.date,
  });

  factory HolidayEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HolidayEntity(
      id: doc.id,
      name: data['name'] as String? ?? 'Unnamed Holiday',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {'name': name, 'date': Timestamp.fromDate(date)};
  }
}

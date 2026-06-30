import 'package:advanced_hrms_mobile/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late AttendanceRepositoryImpl repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = AttendanceRepositoryImpl(firestore: firestore);
  });

  test('clockIn creates a present record', () async {
    final r = await repo.clockIn('u1');
    expect(r.status, 'present');
    expect(r.checkInTime, isNotNull);
  });

  test('double clockIn on the same day is rejected', () async {
    await repo.clockIn('u1');
    expect(() => repo.clockIn('u1'), throwsA(isA<Exception>()));
  });

  test('clockOut without clockIn is rejected', () {
    expect(() => repo.clockOut('u1'), throwsA(isA<Exception>()));
  });

  test(
    'clockOut after clockIn records checkout; double clockOut rejected',
    () async {
      await repo.clockIn('u1');
      final r = await repo.clockOut('u1');
      expect(r.checkOutTime, isNotNull);
      expect(() => repo.clockOut('u1'), throwsA(isA<Exception>()));
    },
  );

  test('getTodayRecord is null before clockIn and present after', () async {
    expect(await repo.getTodayRecord('u1'), isNull);
    await repo.clockIn('u1');
    final rec = await repo.getTodayRecord('u1');
    expect(rec, isNotNull);
    expect(rec!.userId, 'u1');
  });

  test('getByDate returns the record for today', () async {
    await repo.clockIn('u1');
    final list = await repo.getByDate(DateTime.now());
    expect(list, hasLength(1));
  });

  test('getHistory includes a record within the range', () async {
    await repo.clockIn('u1');
    final now = DateTime.now();
    final list = await repo.getHistory(
      userId: 'u1',
      startDate: now.subtract(const Duration(days: 1)),
      endDate: now.add(const Duration(days: 1)),
    );
    expect(list, hasLength(1));
  });
}

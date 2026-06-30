import 'package:advanced_hrms_mobile/features/leave/data/repositories/leave_repository_impl.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late LeaveRepositoryImpl repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = LeaveRepositoryImpl(firestore: firestore);
  });

  test('applyLeave creates a pending request with correct day count', () async {
    final r = await repo.applyLeave(
      userId: 'u1',
      userName: 'U',
      type: 'casual',
      startDate: DateTime(2026, 6),
      endDate: DateTime(2026, 6, 3),
      reason: 'trip',
    );
    expect(r.status, 'pending');
    expect(r.totalDays, 3);
  });

  test('applyLeave rejects end-before-start', () {
    expect(
      () => repo.applyLeave(
        userId: 'u1',
        userName: 'U',
        type: 'casual',
        startDate: DateTime(2026, 6, 5),
        endDate: DateTime(2026, 6),
        reason: 'x',
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('applyLeave rejects an overlapping request', () async {
    await repo.applyLeave(
      userId: 'u1',
      userName: 'U',
      type: 'casual',
      startDate: DateTime(2026, 6),
      endDate: DateTime(2026, 6, 3),
      reason: 'x',
    );
    expect(
      () => repo.applyLeave(
        userId: 'u1',
        userName: 'U',
        type: 'casual',
        startDate: DateTime(2026, 6, 2),
        endDate: DateTime(2026, 6, 4),
        reason: 'y',
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('approveLeave acts only on a pending request', () async {
    final r = await repo.applyLeave(
      userId: 'u1',
      userName: 'U',
      type: 'casual',
      startDate: DateTime(2026, 7),
      endDate: DateTime(2026, 7, 2),
      reason: 'x',
    );
    await repo.approveLeave(r.id, 'admin1');

    final leaves = await repo.getUserLeaves('u1');
    expect(leaves.single.status, 'approved');
    expect(leaves.single.approvedBy, 'admin1');

    // A second decision on an already-decided request must fail.
    expect(() => repo.rejectLeave(r.id, 'no'), throwsA(isA<Exception>()));
  });
}

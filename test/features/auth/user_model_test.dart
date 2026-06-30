import 'package:advanced_hrms_mobile/features/auth/data/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromFirestore applies safe defaults for missing fields', () async {
    final fs = FakeFirebaseFirestore();
    await fs.collection('users').doc('u1').set({'email': 'a@b.com'});
    final doc = await fs.collection('users').doc('u1').get();

    final model = UserModel.fromFirestore(doc);
    expect(model.uid, 'u1');
    expect(model.email, 'a@b.com');
    expect(model.role, 'employee'); // default role
    expect(model.isActive, isTrue); // default active
    expect(model.permissions, isEmpty);
    expect(model.displayName, 'a'); // derived from email local-part
  });

  test('fromFirestore reads explicit fields', () async {
    final fs = FakeFirebaseFirestore();
    await fs.collection('users').doc('u2').set({
      'email': 'x@y.com',
      'displayName': 'Jane Doe',
      'role': 'admin',
      'isActive': false,
      'permissions': ['a.b'],
    });
    final doc = await fs.collection('users').doc('u2').get();

    final model = UserModel.fromFirestore(doc);
    expect(model.role, 'admin');
    expect(model.isActive, isFalse);
    expect(model.permissions, ['a.b']);
    expect(model.displayName, 'Jane Doe');
  });

  test('toFirestore round-trips through fromFirestore', () async {
    final fs = FakeFirebaseFirestore();
    final model = UserModel(
      uid: 'u3',
      email: 'e@e.com',
      displayName: 'A B',
      role: 'manager',
      permissions: const ['p.q'],
      createdAt: DateTime(2026),
    );
    await fs.collection('users').doc('u3').set(model.toFirestore());
    final back = UserModel.fromFirestore(
      await fs.collection('users').doc('u3').get(),
    );
    expect(back.email, 'e@e.com');
    expect(back.role, 'manager');
    expect(back.permissions, ['p.q']);
    expect(back.displayName, 'A B');
  });

  test(
    'displayName falls back to first + last when displayName missing',
    () async {
      final fs = FakeFirebaseFirestore();
      await fs.collection('users').doc('u4').set({
        'email': 'e@e.com',
        'firstName': 'John',
        'lastName': 'Doe',
      });
      final doc = await fs.collection('users').doc('u4').get();
      expect(UserModel.fromFirestore(doc).displayName, 'John Doe');
    },
  );

  test('fromMap and fromEntity build a consistent model', () {
    final m = UserModel.fromMap({
      'email': 'z@z.com',
      'role': 'recruiter',
    }, 'u5');
    expect(m.uid, 'u5');
    expect(m.role, 'recruiter');

    final e = UserModel.fromEntity(m);
    expect(e.uid, 'u5');
    expect(e.role, 'recruiter');
  });
}

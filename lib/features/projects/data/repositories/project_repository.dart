import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/project_entity.dart';

class ProjectRepository {
  ProjectRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference get _ref => _firestore.collection('projects');

  Stream<List<ProjectEntity>> watchAll() {
    return _ref
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ProjectEntity.fromFirestore).toList());
  }

  Future<void> create(ProjectEntity project) async {
    await _ref.add(project.toCreateMap());
  }

  Future<void> setStatus(String id, String status) async {
    await _ref.doc(id).update({'status': status});
  }

  Future<void> setProgress(String id, int progress) async {
    await _ref.doc(id).update({'progress': progress.clamp(0, 100)});
  }

  Future<void> delete(String id) async {
    await _ref.doc(id).delete();
  }
}

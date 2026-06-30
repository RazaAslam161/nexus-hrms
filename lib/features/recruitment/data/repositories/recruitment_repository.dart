import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/recruitment_entities.dart';

class RecruitmentRepository {
  RecruitmentRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference get _jobs => _firestore.collection('jobs');
  CollectionReference get _applicants => _firestore.collection('applicants');

  Stream<List<JobEntity>> watchJobs() {
    return _jobs
        .orderBy('postedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(JobEntity.fromFirestore).toList());
  }

  Stream<List<ApplicantEntity>> watchApplicants() {
    return _applicants
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ApplicantEntity.fromFirestore).toList());
  }

  // Job authoring (createJob/setJobStatus) is intentionally not implemented in
  // v1 — the Openings tab is read-only/preview. Applicant pipeline moves below
  // are supported. See README "Roadmap".

  Future<void> moveApplicant(String id, String stage) async {
    await _applicants.doc(id).update({'stage': stage});
  }
}

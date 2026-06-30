import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/recruitment_repository.dart';
import '../../domain/entities/recruitment_entities.dart';

final recruitmentRepositoryProvider = Provider<RecruitmentRepository>((ref) {
  return RecruitmentRepository(firestore: ref.watch(firestoreProvider));
});

final jobsProvider = StreamProvider<List<JobEntity>>((ref) {
  return ref.watch(recruitmentRepositoryProvider).watchJobs();
});

final applicantsProvider = StreamProvider<List<ApplicantEntity>>((ref) {
  return ref.watch(recruitmentRepositoryProvider).watchApplicants();
});

final recruitmentActionProvider = Provider<RecruitmentRepository>((ref) {
  return ref.watch(recruitmentRepositoryProvider);
});

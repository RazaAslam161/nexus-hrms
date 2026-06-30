import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/review_repository.dart';
import '../../domain/entities/review_entity.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(firestore: ref.watch(firestoreProvider));
});

final reviewsProvider = StreamProvider<List<ReviewEntity>>((ref) {
  return ref.watch(reviewRepositoryProvider).watchAll();
});

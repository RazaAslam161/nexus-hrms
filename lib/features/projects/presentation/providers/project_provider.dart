import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/repositories/project_repository.dart';
import '../../domain/entities/project_entity.dart';

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepository(firestore: ref.watch(firestoreProvider));
});

final projectsProvider = StreamProvider<List<ProjectEntity>>((ref) {
  return ref.watch(projectRepositoryProvider).watchAll();
});

final projectActionProvider =
    NotifierProvider<ProjectActionNotifier, AsyncValue<void>>(
      ProjectActionNotifier.new,
    );

class ProjectActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  ProjectRepository get _repo => ref.read(projectRepositoryProvider);

  Future<void> create(ProjectEntity project) async {
    state = const AsyncValue.loading();
    try {
      await _repo.create(project);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> setStatus(String id, String status) =>
      _repo.setStatus(id, status);

  Future<void> setProgress(String id, int progress) =>
      _repo.setProgress(id, progress);

  Future<void> remove(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repo.delete(id);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

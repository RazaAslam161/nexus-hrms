import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/holiday_repository.dart';
import '../../domain/entities/holiday_entity.dart';

final holidayRepositoryProvider = Provider<HolidayRepository>((ref) {
  return HolidayRepository();
});

// Stream of upcoming holidays
final upcomingHolidaysProvider = StreamProvider<List<HolidayEntity>>((ref) {
  return ref.watch(holidayRepositoryProvider).watchUpcomingHolidays();
});

// Action provider for CRUD
final holidayActionProvider =
    NotifierProvider<HolidayActionNotifier, AsyncValue<void>>(
      HolidayActionNotifier.new,
    );

class HolidayActionNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<void> addHoliday(String name, DateTime date) async {
    state = const AsyncValue.loading();
    try {
      await ref
          .read(holidayRepositoryProvider)
          .createHoliday(name: name, date: date);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteHoliday(String id) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(holidayRepositoryProvider).deleteHoliday(id);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

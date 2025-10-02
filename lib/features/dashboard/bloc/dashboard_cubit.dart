import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/db/app_database.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final AppDatabase db;
  final int userId; // logged-in user
  final List<String> categories = ['Books', 'Gadgets', 'Art', 'Tech'];
  final Map<String, StreamSubscription<int>> _subscriptions = {};

  DashboardCubit(this.db, this.userId) : super(DashboardState.initial()) {
    _subscribeCounts();
  }

  void _subscribeCounts() {
    for (final category in categories) {
      _subscriptions[category]?.cancel();
      _subscriptions[category] = db
          .watchCountByCategory(category, userId)
          .listen((count) {
            final updatedCounts = Map<String, int>.from(state.counts);
            updatedCounts[category] = count;
            emit(state.copyWith(counts: updatedCounts, loading: false));
          });
    }
  }

  Future<void> refresh() async {
    emit(state.copyWith(loading: true));
    await Future.delayed(const Duration(milliseconds: 600));
    emit(state.copyWith(loading: false));
  }

  @override
  Future<void> close() {
    for (final sub in _subscriptions.values) {
      sub.cancel();
    }
    return super.close();
  }
}

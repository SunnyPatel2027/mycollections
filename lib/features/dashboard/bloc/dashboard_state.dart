import 'package:equatable/equatable.dart';

class DashboardState extends Equatable {
  final Map<String, int> counts;
  final bool loading;

  const DashboardState({required this.counts, this.loading = false});

  factory DashboardState.initial() =>
      const DashboardState(counts: {}, loading: true);

  DashboardState copyWith({Map<String, int>? counts, bool? loading}) {
    return DashboardState(
      counts: counts ?? this.counts,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [counts, loading];
}

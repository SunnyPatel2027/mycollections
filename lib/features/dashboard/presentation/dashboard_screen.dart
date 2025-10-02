import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/unfocus.dart';
import 'package:go_router/go_router.dart';
import '../bloc/dashboard_cubit.dart';
import '../bloc/dashboard_state.dart';
import '../../../core/db/app_database.dart';
import '../../auth/bloc/auth_cubit.dart';
import '../../auth/bloc/auth_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();
    final authState = context.watch<AuthCubit>().state;
    final userId = authState is AuthSuccess ? authState.userId : 0;

    return BlocProvider(
      create: (_) => DashboardCubit(db, userId),
      child: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          final cubit = context.read<DashboardCubit>();
          final categories = cubit.categories;

          return UnfocusOnTap(
            child: Scaffold(
              appBar: AppBar(
                title: const Text('LIVINE'),
                actions: [
                  IconButton(
                    onPressed: () => context.push(Routes.profile),
                    icon: const Icon(Icons.person),
                  ),
                ],
              ),
              body: RefreshIndicator(
                onRefresh: cubit.refresh,
                child: state.loading && state.counts.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 1.2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: categories.length,
                        itemBuilder: (_, index) {
                          final category = categories[index];
                          final count = state.counts[category] ?? 0;

                          return GestureDetector(
                            onTap: () =>
                                context.push(Routes.items, extra: category),
                            child: Card(
                              color: Colors.red.shade50,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _iconForCategory(category),
                                      size: 40,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      category,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text('$count items'),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Books':
        return Icons.book;
      case 'Gadgets':
        return Icons.phone_android;
      case 'Art':
        return Icons.brush;
      case 'Tech':
        return Icons.computer;
      default:
        return Icons.category;
    }
  }
}

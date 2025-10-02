import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/router/app_router.dart';
import 'core/themes/app_theme.dart';
import 'core/db/app_database.dart';
import 'features/auth/bloc/auth_cubit.dart';
import 'features/auth/data/auth_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await AppDatabase.create();
  final authRepo = AuthRepository(db);
  runApp(MyApp(db: db, authRepo: authRepo));
}

class MyApp extends StatelessWidget {
  final AppDatabase db;
  final AuthRepository authRepo;
  const MyApp({super.key, required this.db, required this.authRepo});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: db),
        RepositoryProvider.value(value: authRepo),
      ],
      child: BlocProvider(
        create: (_) => AuthCubit(authRepo)..checkSession(),
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'LIVINE',
          theme: AppTheme.light,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}

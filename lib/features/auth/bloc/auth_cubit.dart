import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_state.dart';
import '../data/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;
  AuthCubit(this.repository) : super(AuthInitial());

  Future<void> login(
    String username,
    String password, {
    bool rememberMe = false,
  }) async {
    emit(AuthLoading());
    final userId = await repository.login(username, password);
    if (userId == null) {
      emit(AuthError("Invalid credentials"));
    } else {
      if (rememberMe) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt("userId", userId);
        await prefs.setString("username", username);
      }
      emit(AuthSuccess(userId, username));
    }
  }

  Future<void> register(
    String username,
    String password, {
    bool rememberMe = true,
  }) async {
    emit(AuthLoading());
    final userId = await repository.register(username, password);
    if (userId == null) {
      emit(AuthError("Username already exists"));
    } else {
      if (rememberMe) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt("userId", userId);
        await prefs.setString("username", username);
      }
      emit(AuthSuccess(userId, username));
    }
  }

  Future<void> checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("userId");
    final username = prefs.getString("username");
    if (userId != null && username != null) {
      emit(AuthSuccess(userId, username));
    } else {
      emit(AuthInitial());
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    emit(AuthInitial());
  }
}

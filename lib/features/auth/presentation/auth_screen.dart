import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/unfocus.dart';
import '../../../core/utils/validators.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_state.dart';
import 'package:go_router/go_router.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _rememberMe = false;

  @override
  Widget build(BuildContext context) {
    return UnfocusOnTap(
      child: Scaffold(
        appBar: AppBar(title: Text(_isLogin ? "Login" : "Register")),
        body: BlocConsumer<AuthCubit, AuthState>(
          listener: (ctx, state) {
            if (state is AuthSuccess) {
              ctx.go(Routes.dashboard);
            } else if (state is AuthError) {
              ScaffoldMessenger.of(
                ctx,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (ctx, state) {
            final loading = state is AuthLoading;
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(labelText: "Username"),
                      validator: Validators.username,
                      enabled: !loading,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordController,
                      decoration: const InputDecoration(labelText: "Password"),
                      obscureText: true,
                      validator: Validators.password,
                      enabled: !loading,
                    ),
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          onChanged: loading
                              ? null
                              : (value) => setState(
                                  () => _rememberMe = value ?? false,
                                ),
                        ),
                        const Text("Remember Me"),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: loading
                          ? null
                          : () {
                              if (!_formKey.currentState!.validate()) return;
                              if (_isLogin) {
                                ctx.read<AuthCubit>().login(
                                  _usernameController.text.trim(),
                                  _passwordController.text,
                                  rememberMe: _rememberMe,
                                );
                              } else {
                                ctx.read<AuthCubit>().register(
                                  _usernameController.text.trim(),
                                  _passwordController.text,
                                  rememberMe: _rememberMe,
                                );
                              }
                            },
                      child: Text(_isLogin ? "Login" : "Register"),
                    ),
                    TextButton(
                      onPressed: loading
                          ? null
                          : () => setState(() => _isLogin = !_isLogin),
                      child: Text(
                        _isLogin
                            ? "No account? Register"
                            : "Have account? Login",
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

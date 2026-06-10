import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;

  AuthCubit(this.authRepository) : super(AuthInitial());

  //  LOGIN
  Future<void> login({required String email, required String password}) async {
    if (email.isEmpty || password.isEmpty) {
      emit(AuthError("All fields are required"));
      return;
    }

    emit(AuthLoading());

    try {
      final result = await authRepository.login(
        email: email,
        password: password,
      );

      final prefs = await SharedPreferences.getInstance();
      final user = result['user'];
      print("USER DATA => $user");

      await prefs.setString("token", result['token']);
      await prefs.setString("name", user['name']);
      await prefs.setString("role", user['role']);

      emit(
        AuthAuthenticated(
          name: user['name'],
          role: user['role'],
        ),
      );
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    if (name.isEmpty || email.isEmpty || password.isEmpty || role.isEmpty) {
      emit(AuthError("All fields are required"));
      return;
    }

    emit(AuthLoading());

    try {
      //  register
      await authRepository.register(
        email: email,
        password: password,
        name: name,
        role: role,
      );

      //  بعدها نعمل login تلقائي
      final result = await authRepository.login(
        email: email,
        password: password,
      );

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString("token", result['token']);
      await prefs.setString("name", result['user']['name']);
      await prefs.setString("role", result['user']['role']);
      emit(
        AuthAuthenticated(
          name: result['user']['name'],
          role: result['user']['role'],
        ),
      );
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  //  FORGET PASSWORD
  Future<void> resetPassword(String email) async {
    if (email.isEmpty) {
      emit(AuthError("Email is required"));
      return;
    }

    emit(AuthLoading());

    try {
      await authRepository.resetPassword(email);
      emit(AuthResetPasswordSuccess());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    emit(AuthInitial());

    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

 
  Future<void> checkUser() async {
    final prefs = await SharedPreferences.getInstance();

    final name = prefs.getString("name");
    final role = prefs.getString("role");

    print("CHECK USER => name: $name, role: $role");

    if (name != null && role != null) {
      emit(AuthAuthenticated(name: name, role: role));
    } else {
      emit(AuthInitial());
    }
    print("SAVED NAME: ${prefs.getString("name")}");
  }

  
}

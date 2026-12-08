
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../authentication/presentation/cubit/auth_cubit.dart';
import '../authentication/presentation/cubit/auth_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
                (route) => false,
          );
        }

        if (state is AuthError &&
            state.operation == AuthOperation.logout) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.card,
          title: Text(
            'SecAware',
            style: TextStyle(
              color: AppColors.white,
            ),
          ),
          iconTheme: IconThemeData(
            color: AppColors.white,
          ),
          actions: [
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final isLoading = state is AuthLoading &&
                    state.operation == AuthOperation.logout;

                return IconButton(
                  tooltip: 'Logout',
                  onPressed: isLoading
                      ? null
                      : () {
                    context.read<AuthCubit>().logout();
                  },
                  icon: Icon(
                    Icons.logout,
                    color: AppColors.white,
                  ),
                );
              },
            ),
          ],
        ),
        body: Center(
          child: Text(
            'Welcome to SecAware',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

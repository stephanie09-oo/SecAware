import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/app_dimensions.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'reset_password_screen.dart';

class VerifyResetCodeScreen extends StatefulWidget {
  final String email;

  const VerifyResetCodeScreen({
    super.key,
    required this.email,
  });

  @override
  State<VerifyResetCodeScreen> createState() =>
      _VerifyResetCodeScreenState();
}

class _VerifyResetCodeScreenState
    extends State<VerifyResetCodeScreen> {
  final TextEditingController codeController =
  TextEditingController();

  bool isVerifying = false;
  bool isResending = false;

  static const int resendCooldown = 60;

  int remainingSeconds = resendCooldown;

  Timer? resendTimer;

  bool get isLoading => isVerifying || isResending;

  @override
  void initState() {
    super.initState();
    startResendTimer();
  }

  @override
  void dispose() {
    resendTimer?.cancel();
    codeController.dispose();
    super.dispose();
  }

  // ================= RESEND TIMER =================

  void startResendTimer() {
    resendTimer?.cancel();

    setState(() {
      remainingSeconds = resendCooldown;
    });

    resendTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        setState(() {
          remainingSeconds--;

          if (remainingSeconds <= 0) {
            remainingSeconds = 0;
            timer.cancel();
          }
        });
      },
    );
  }

  // ================= VERIFY RESET CODE =================

  Future<void> verifyCode() async {
    if (isLoading) return;

    final code = codeController.text.trim();

    if (!RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      showMessage('Please enter a valid 6-digit code');
      return;
    }

    final cubit = context.read<AuthCubit>();

    if (cubit.state is AuthLoading) return;

    FocusScope.of(context).unfocus();

    setState(() => isVerifying = true);

    try {
      await cubit.verifyResetCode(
        email: widget.email,
        code: code,
      );

      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;

      final state = cubit.state;

      if (state is AuthResetCodeVerified) {
        final token = state.response.resetToken;

        if (token.trim().isEmpty) {
          showMessage(
            'Unable to verify the reset request',
          );
          return;
        }

        codeController.clear();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResetPasswordScreen(
              token: token,
            ),
          ),
        );
      } else if (state is AuthError &&
          state.operation == AuthOperation.verifyResetCode) {
        showMessage(state.message);
      }
    } finally {
      if (mounted) {
        setState(() => isVerifying = false);
      }
    }
  }

  // ================= RESEND CODE =================

  Future<void> resendCode() async {
    if (isLoading || remainingSeconds > 0) return;

    final cubit = context.read<AuthCubit>();

    if (cubit.state is AuthLoading) return;

    FocusScope.of(context).unfocus();

    setState(() => isResending = true);

    try {
      await cubit.forgotPassword(
        email: widget.email,
      );

      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;

      final state = cubit.state;

      if (state is AuthSuccess &&
          state.operation == AuthOperation.forgotPassword) {
        codeController.clear();

        startResendTimer();

        showMessage(
          'If an account exists, a reset code has been sent.',
        );
      } else if (state is AuthError &&
          state.operation == AuthOperation.forgotPassword) {
        showMessage(state.message);
      }
    } finally {
      if (mounted) {
        setState(() => isResending = false);
      }
    }
  }

  // ================= SHOW MESSAGE =================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompactHeight =
                  constraints.maxHeight < 650;

              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    width: AppDimensions.contentWidth(context),
                    padding: EdgeInsets.all(
                      isCompactHeight ? 14 : 18,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                      children: [
                        // Back button
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: isLoading
                                ? null
                                : () {
                              Navigator.pop(context);
                            },
                            tooltip: 'Go back',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: AppColors.white,
                              size: 20,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Verification icon
                        Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.cyan,
                          size: isCompactHeight ? 38 : 44,
                        ),

                        const SizedBox(height: 14),

                        // Title
                        const Text(
                          'Verify Reset Code',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 7),

                        // Description
                        const Text(
                          'Enter the 6-digit verification code '
                              'sent to your email address.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.grey,
                            fontSize: 11,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Email
                        Text(
                          widget.email,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.cyan,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Code label
                        const Text(
                          'VERIFICATION CODE',
                          style: TextStyle(
                            color: AppColors.grey,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 5),

                        // Code input
                        TextField(
                          controller: codeController,
                          enabled: !isLoading,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          textAlign: TextAlign.center,
                          maxLength: 6,
                          autocorrect: false,
                          enableSuggestions: false,
                          autofillHints: const [
                            AutofillHints.oneTimeCode,
                          ],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          onSubmitted: (_) => verifyCode(),
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 8,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: '000000',
                            hintStyle: const TextStyle(
                              color: Color(0xFF526078),
                              fontSize: 22,
                              letterSpacing: 8,
                            ),
                            filled: true,
                            fillColor: AppColors.inputBackground,
                            contentPadding:
                            const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.inputRadius,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.inputRadius,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.cyan,
                              ),
                            ),
                            disabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.inputRadius,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Verify button
                        SizedBox(
                          height: 42,
                          child: ElevatedButton(
                            onPressed:
                            isLoading ? null : verifyCode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.background,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.inputRadius,
                                ),
                              ),
                            ),
                            child: isVerifying
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.cyan,
                              ),
                            )
                                : const Row(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Verify Code',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 7),
                                Icon(
                                  Icons.arrow_forward,
                                  size: 15,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Resend description
                        const Text(
                          "Didn't receive the code?",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.grey,
                            fontSize: 11,
                          ),
                        ),

                        // Resend button
                        TextButton(
                          onPressed:
                          isLoading || remainingSeconds > 0
                              ? null
                              : resendCode,
                          child: isResending
                              ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.cyan,
                            ),
                          )
                              : Text(
                            remainingSeconds > 0
                                ? 'Resend Code in ${remainingSeconds}s'
                                : 'Resend Code',
                            style: TextStyle(
                              color: remainingSeconds > 0
                                  ? AppColors.grey
                                  : AppColors.cyan,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        // Back to login
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/login',
                                  (route) => false,
                            );
                          },
                          child: const Text(
                            'Back to Login',
                            style: TextStyle(
                              color: AppColors.cyan,
                              fontSize: 11,
                            ),
                          ),
                        ),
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
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/injector.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/global_snack_bar.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class OtpPage extends StatefulWidget {
  final String phone;
  const OtpPage({super.key, required this.phone});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  static const _otpLength = 6;
  static const _initialSeconds = 60;

  final List<TextEditingController> _otpControllers = List.generate(
    _otpLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    _otpLength,
    (_) => FocusNode(),
  );

  int _remainingSeconds = _initialSeconds;
  Timer? _timer;

  @override
  void dispose() {
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  void _showSnack(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    showGlobalSnackBar(message, isError: isError);
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        setState(() => _remainingSeconds = 0);
        timer.cancel();
        return;
      }
      setState(() => _remainingSeconds -= 1);
    });
  }

  void _resend(BuildContext context) {
    context.read<AuthBloc>().add(SendOtpPressed(widget.phone));
    setState(() => _remainingSeconds = _initialSeconds);
    _startTimer();
  }

  String _otpValue() => _otpControllers.map((c) => c.text.trim()).join();

  void _clearOtp() {
    for (final c in _otpControllers) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
  }

  void _submit(BuildContext context) {
    final otp = _otpValue();
    if (otp.length != _otpLength) {
      _showSnack(context, 'Enter the OTP sent to your number.');
      return;
    }
    context.read<AuthBloc>().add(VerifyOtpPressed(widget.phone, otp));
  }

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    return BlocProvider(
      create: (_) => sl<AuthBloc>(),
      child: Builder(
        builder: (context) {
          return BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthFailure) {
                _showSnack(context, state.message, isError: true);
              }
              if (state is AuthLoggedIn) {
                Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
              }
            },
            child: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: AppSizes.screenHeight * 0.3),
                      _Header(phone: widget.phone),
                      const SizedBox(height: 24),
                      _OtpBoxes(
                        controllers: _otpControllers,
                        focusNodes: _focusNodes,
                        onFilled: () => _submit(context),
                      ),
                      const SizedBox(height: 14),
                      _TimerRow(
                        remainingSeconds: _remainingSeconds,
                        onResend: _remainingSeconds == 0
                            ? () => _resend(context)
                            : null,
                      ),
                      const SizedBox(height: 14),
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          final isLoading = state is AuthLoading;
                          return SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton(
                              onPressed: isLoading
                                  ? null
                                  : () => _submit(context),
                              child: isLoading
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                      ),
                                    )
                                  : const Text('Verify OTP'),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          _timer?.cancel();
                          _clearOtp();
                        },
                        child: const Text('Clear OTP'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String phone;
  const _Header({required this.phone});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Verify OTP',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text('Enter the code sent to $phone'),
      ],
    );
  }
}

class _OtpBoxes extends StatelessWidget {
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final VoidCallback onFilled;

  const _OtpBoxes({
    required this.controllers,
    required this.focusNodes,
    required this.onFilled,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(controllers.length, (index) {
        return SizedBox(
          width: 44,
          child: TextField(
            controller: controllers[index],
            focusNode: focusNodes[index],
            keyboardType: TextInputType.number,
            textInputAction: index == controllers.length - 1
                ? TextInputAction.done
                : TextInputAction.next,
            maxLength: 1,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                if (index < controllers.length - 1) {
                  focusNodes[index + 1].requestFocus();
                } else {
                  FocusScope.of(context).unfocus();
                  onFilled();
                }
                return;
              }
              if (index > 0) focusNodes[index - 1].requestFocus();
            },
          ),
        );
      }),
    );
  }
}

class _TimerRow extends StatelessWidget {
  final int remainingSeconds;
  final VoidCallback? onResend;

  const _TimerRow({required this.remainingSeconds, required this.onResend});

  @override
  Widget build(BuildContext context) {
    final canResend = onResend != null;
    final secondsText = remainingSeconds == 0
        ? '00'
        : remainingSeconds.toString().padLeft(2, '0');
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Resend in 00:$secondsText'),
        const SizedBox(width: 10),
        TextButton(
          onPressed: canResend ? onResend : null,
          child: const Text('Send Again'),
        ),
      ],
    );
  }
}

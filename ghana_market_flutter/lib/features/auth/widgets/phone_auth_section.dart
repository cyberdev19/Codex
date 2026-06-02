import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/auth_controller.dart';
import 'auth_text_field.dart';

class PhoneAuthSection extends ConsumerStatefulWidget {
  const PhoneAuthSection({
    super.key,
    required this.loading,
    this.displayName,
  });

  final bool loading;
  final String? Function()? displayName;

  @override
  ConsumerState<PhoneAuthSection> createState() => _PhoneAuthSectionState();
}

class _PhoneAuthSectionState extends ConsumerState<PhoneAuthSection> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();

  String? _verificationId;
  int? _resendToken;
  bool _codeSent = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Divider(color: Theme.of(context).colorScheme.outline),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'or continue another way',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Expanded(
              child: Divider(color: Theme.of(context).colorScheme.outline),
            ),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton.tonalIcon(
          onPressed: widget.loading ? null : _signInWithGoogle,
          icon: const Icon(Icons.g_mobiledata),
          label: const Text('Continue with Google'),
        ),
        const SizedBox(height: 12),
        AuthTextField(
          controller: _phoneController,
          label: 'Phone number',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: widget.loading ? null : _sendCode,
          icon: Icon(_codeSent ? Icons.refresh : Icons.sms_outlined),
          label: Text(_codeSent ? 'Resend SMS code' : 'Send SMS code'),
        ),
        if (_codeSent) ...[
          const SizedBox(height: 10),
          AuthTextField(
            controller: _codeController,
            label: 'SMS code',
            icon: Icons.password_outlined,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: widget.loading ? null : _verifyCode,
            icon: const Icon(Icons.verified_user_outlined),
            label: const Text('Verify and continue'),
          ),
        ],
      ],
    );
  }

  Future<void> _signInWithGoogle() async {
    await ref.read(authControllerProvider.notifier).signInWithGoogle();
  }

  Future<void> _sendCode() async {
    final phoneNumber = _phoneController.text.trim();
    if (phoneNumber.isEmpty) {
      _showSnackBar('Enter your phone number first.');
      return;
    }

    final result =
        await ref.read(authControllerProvider.notifier).startPhoneVerification(
              phoneNumber: phoneNumber,
              displayName: widget.displayName?.call(),
              resendToken: _resendToken,
            );

    if (!mounted || result == null || result.autoCompleted) {
      return;
    }

    setState(() {
      _verificationId = result.verificationId;
      _resendToken = result.resendToken;
      _codeSent = result.verificationId != null;
    });

    if (_codeSent) {
      _showSnackBar('SMS code sent.');
    }
  }

  Future<void> _verifyCode() async {
    final verificationId = _verificationId;
    final smsCode = _codeController.text.trim();

    if (verificationId == null) {
      _showSnackBar('Send an SMS code first.');
      return;
    }

    if (smsCode.isEmpty) {
      _showSnackBar('Enter the SMS code.');
      return;
    }

    await ref.read(authControllerProvider.notifier).confirmPhoneCode(
          verificationId: verificationId,
          smsCode: smsCode,
          displayName: widget.displayName?.call(),
        );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

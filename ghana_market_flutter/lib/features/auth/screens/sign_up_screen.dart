import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/form_validators.dart';
import '../../../core/widgets/app_error_banner.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_action_button.dart';
import '../widgets/auth_switch_prompt.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/phone_auth_section.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final errorMessage = authState.hasError ? authState.error.toString() : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Start shopping securely',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your account connects marketplace identity, chat, escrow checkout, and delivery details.',
                    ),
                    const SizedBox(height: 22),
                    if (errorMessage != null) ...[
                      AppErrorBanner(message: errorMessage),
                      const SizedBox(height: 14),
                    ],
                    AuthTextField(
                      controller: _nameController,
                      label: 'Full name',
                      icon: Icons.person_outline,
                      validator: (value) {
                        return FormValidators.requiredText(value, 'Full name');
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    AuthTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: FormValidators.email,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    AuthTextField(
                      controller: _passwordController,
                      label: 'Password',
                      icon: Icons.lock_outline,
                      obscureText: true,
                      validator: FormValidators.password,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 18),
                    AuthActionButton(
                      label: 'Create account',
                      icon: Icons.person_add_alt_1,
                      loading: authState.isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 18),
                    PhoneAuthSection(
                      loading: authState.isLoading,
                      displayName: () => _nameController.text,
                    ),
                    const SizedBox(height: 10),
                    AuthSwitchPrompt(
                      prompt: 'Already have an account?',
                      actionLabel: 'Sign in',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final created = await ref.read(authControllerProvider.notifier).signUp(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );

    if (created && mounted) {
      Navigator.pop(context);
    }
  }
}

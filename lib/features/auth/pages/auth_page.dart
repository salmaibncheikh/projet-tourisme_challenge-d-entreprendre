import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_controller.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../theme/app_theme.dart';

enum AuthMode { signIn, signUp }

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({
    super.key,
    this.initialMode = AuthMode.signIn,
  });

  final AuthMode initialMode;

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  late AuthMode _mode;

  final _fullNameController = TextEditingController();
  final _countryController = TextEditingController(text: 'Tunisia');
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _countryController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _submitting = true);
    final controller = ref.read(appControllerProvider.notifier);

    try {
      final user = switch (_mode) {
        AuthMode.signIn => await controller.signIn(
            email: _emailController.text,
            password: _passwordController.text,
          ),
        AuthMode.signUp => await controller.signUp(
            fullName: _fullNameController.text,
            email: _emailController.text,
            password: _passwordController.text,
            country: _countryController.text,
          ),
      };

      if (!mounted) {
        return;
      }

      if (_mode == AuthMode.signUp ||
          (!user.isGuest && !user.onboardingCompleted)) {
        context.go('/interests');
      } else {
        context.go('/home');
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _sendResetLink() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email first.')),
      );
      return;
    }

    try {
      await ref.read(appControllerProvider.notifier).sendPasswordReset(email);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset instructions have been sent.'),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _continueAsGuest() async {
    await ref.read(appControllerProvider.notifier).continueAsGuest();
    if (!mounted) {
      return;
    }
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => context.go('/splash'),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const HKeyetnaImage(
                          path: 'assets/images/mockups/auth-cover.jpg',
                          height: 200,
                          width: double.infinity,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _mode == AuthMode.signIn
                              ? 'Welcome back'
                              : 'Create your account',
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: AppColors.mediterraneanBlue,
                                fontSize: 32,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _mode == AuthMode.signIn
                              ? 'Continue your Tunisia journey where you left off.'
                              : 'Join our community of travelers and support local Tunisia.',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 20),
                        SegmentedButton<AuthMode>(
                          segments: const [
                            ButtonSegment<AuthMode>(
                              value: AuthMode.signIn,
                              label: Text('Sign in'),
                            ),
                            ButtonSegment<AuthMode>(
                              value: AuthMode.signUp,
                              label: Text('Sign up'),
                            ),
                          ],
                          selected: {_mode},
                          onSelectionChanged: (selection) {
                            setState(() => _mode = selection.first);
                          },
                        ),
                        const SizedBox(height: 20),
                        if (_mode == AuthMode.signUp) ...[
                          TextFormField(
                            controller: _fullNameController,
                            decoration: const InputDecoration(
                              labelText: 'Full name',
                              prefixIcon: Icon(Icons.person_rounded),
                            ),
                            validator: (value) {
                              if (_mode == AuthMode.signUp &&
                                  (value == null || value.trim().length < 3)) {
                                return 'Enter a full name.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _countryController,
                            decoration: const InputDecoration(
                              labelText: 'Home country',
                              prefixIcon: Icon(Icons.flag_rounded),
                            ),
                            validator: (value) {
                              if (_mode == AuthMode.signUp &&
                                  (value == null || value.trim().isEmpty)) {
                                return 'Enter a country.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(Icons.mail_rounded),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty ||
                                !value.contains('@')) {
                              return 'Enter a valid email.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_rounded),
                            suffixIcon: TextButton(
                              onPressed: _mode == AuthMode.signIn
                                  ? _sendResetLink
                                  : null,
                              child: const Text('Forgot?'),
                            ),
                          ),
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.trim().length < 6) {
                              return 'Use at least 6 characters.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        if (appState.errorMessage != null &&
                            appState.errorMessage!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              appState.errorMessage!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.redAccent),
                            ),
                          ),
                        FilledButton(
                          onPressed: _submitting ? null : _submit,
                          child: Text(
                            _submitting
                                ? 'Please wait...'
                                : _mode == AuthMode.signIn
                                    ? 'Sign in'
                                    : 'Create account',
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _submitting ? null : _continueAsGuest,
                          child: const Text('Continue as guest'),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                _mode = _mode == AuthMode.signIn
                                    ? AuthMode.signUp
                                    : AuthMode.signIn;
                              });
                            },
                            child: Text(
                              _mode == AuthMode.signIn
                                  ? 'New here? Create account'
                                  : 'Already have an account? Sign in',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

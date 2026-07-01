import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/primary_button.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String errorText = '';
  bool loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      errorText = '';
      loading = true;
    });

    final auth = context.read<AuthProvider>();
    if (_emailCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty) {
      setState(() {
        errorText = 'Email and password are required.';
        loading = false;
      });
      return;
    }

    if (!isLogin) {
      if (_nameCtrl.text.trim().length < 2) {
        setState(() {
          errorText = 'Please enter your full name.';
          loading = false;
        });
        return;
      }
      if (_passwordCtrl.text != _confirmCtrl.text) {
        setState(() {
          errorText = 'Passwords do not match.';
          loading = false;
        });
        return;
      }
    }

    final result = isLogin
        ? await auth.login(_emailCtrl.text, _passwordCtrl.text)
        : await auth.register(_nameCtrl.text, _emailCtrl.text, _passwordCtrl.text);

    if (!result.ok) {
      setState(() {
        errorText = result.error ?? 'Something went wrong.';
        loading = false;
      });
      return;
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  const Text('Ova AI',
                      style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text('Early Detection, Better Protection',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () => setState(() => isLogin = true),
                                child: Text('Sign In', style: TextStyle(color: isLogin ? AppColors.primary : Colors.grey)),
                              ),
                            ),
                            Expanded(
                              child: TextButton(
                                onPressed: () => setState(() => isLogin = false),
                                child: Text('Sign Up', style: TextStyle(color: !isLogin ? AppColors.primary : Colors.grey)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (!isLogin)
                          TextField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(labelText: 'Full Name'),
                          ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _emailCtrl,
                          decoration: const InputDecoration(labelText: 'Email'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _passwordCtrl,
                          decoration: const InputDecoration(labelText: 'Password'),
                          obscureText: true,
                        ),
                        if (!isLogin) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: _confirmCtrl,
                            decoration: const InputDecoration(labelText: 'Confirm Password'),
                            obscureText: true,
                          ),
                        ],
                        if (errorText.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(errorText, style: const TextStyle(color: Colors.red, fontSize: 12)),
                        ],
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: isLogin ? 'Sign In' : 'Create Account',
                          onPressed: _submit,
                          isLoading: loading,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Your data stays on your device.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

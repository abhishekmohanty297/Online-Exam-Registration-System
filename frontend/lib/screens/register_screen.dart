import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';
import 'faculty_dashboard.dart';
import 'student_dashboard.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _role = 'student';
  bool _loading = false;
  bool _obscure = true;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final result = await AuthService.register(
        username: _usernameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        role: _role,
      );
      if (!mounted) return;

      if (result['success']) {
        final userData = result['data']['user'];
        final userRole = userData['role'];

        if (userRole == 'faculty') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const FacultyDashboard()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const StudentDashboard()),
          );
        }
      } else {
        final err = result['error'];
        String msg = 'Registration failed';
        if (err is Map) {
          msg = err.values.expand((v) => v is List ? v : [v]).join('\n');
        }
        showSnack(context, msg, error: true);
      }
    } catch (e) {
      if (mounted) showSnack(context, 'Network error: $e', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Logo
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.school, size: 44, color: Colors.white),
                ),
                const SizedBox(height: 24),
                const Text('ExamReg',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textMain)),
                const SizedBox(height: 36),

                // Registration Container
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Create Account',
                            style: TextStyle(
                                fontSize: 20, 
                                fontWeight: FontWeight.bold, 
                                color: AppTheme.textMain)),
                        const SizedBox(height: 20),

                        // Username
                        TextFormField(
                          controller: _usernameCtrl,
                          style: const TextStyle(color: AppTheme.textMain),
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            labelStyle: TextStyle(color: AppTheme.textSub),
                            prefixIcon: Icon(Icons.person_outline, color: AppTheme.textSub),
                          ),
                          validator: (v) => v != null && v.length >= 3 ? null : 'Min 3 characters',
                        ),
                        const SizedBox(height: 16),

                        // Email
                        TextFormField(
                          controller: _emailCtrl,
                          style: const TextStyle(color: AppTheme.textMain),
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            labelStyle: TextStyle(color: AppTheme.textSub),
                            prefixIcon: Icon(Icons.email_outlined, color: AppTheme.textSub),
                          ),
                          validator: (v) => v != null && v.contains('@') ? null : 'Enter a valid email',
                        ),
                        const SizedBox(height: 16),

                        // Password
                        TextFormField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          style: const TextStyle(color: AppTheme.textMain),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: const TextStyle(color: AppTheme.textSub),
                            prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.textSub),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: AppTheme.textSub),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) => v != null && v.length >= 6 ? null : 'Min 6 characters',
                        ),
                        const SizedBox(height: 16),

                        // Role selector
                        DropdownButtonFormField<String>(
                          value: _role,
                          dropdownColor: AppTheme.cardColor,
                          style: const TextStyle(color: AppTheme.textMain),
                          decoration: const InputDecoration(
                            labelText: 'Role',
                            labelStyle: TextStyle(color: AppTheme.textSub),
                            prefixIcon: Icon(Icons.badge_outlined, color: AppTheme.textSub),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'student', child: Text('Student')),
                            DropdownMenuItem(value: 'faculty', child: Text('Faculty')),
                          ],
                          onChanged: (v) => setState(() => _role = v!),
                        ),
                        const SizedBox(height: 24),

                        LoadingButton(
                          loading: _loading,
                          onPressed: _register,
                          label: 'Create Account',
                          icon: Icons.person_add,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Sign In Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? ', style: TextStyle(color: AppTheme.textSub)),
                    TextButton(
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      ),
                      child: const Text('Sign In',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}
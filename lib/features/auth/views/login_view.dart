import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../dashboard/views/dashboard_view.dart';
import '../controllers/auth_controller.dart';
import '../widgets/login_header.dart';
import '../widgets/role_selector.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthController _controller = AuthController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _controller.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final success = await _controller.login(
      username: _usernameController.text,
      password: _passwordController.text,
    );

    if (!success || !mounted) return;

    final role = _controller.currentProfile?.role ?? 'warga';

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => DashboardView(role: role)),
    );
  }

  Widget _buildLoginCard() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Masuk ke Akun',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                )
              ),
              const SizedBox(height: 8),
              const Text(
                'Pilih jenis akun, lalu masukkan username dan kata sandi.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.w600, height: 1.4),
              ),
              const SizedBox(height: 24),
              RoleSelector(
                selectedRole: _controller.selectedRole,
                onChanged: _controller.changeRole,
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _usernameController,
                label: 'Username',
                hintText: 'Contoh: admin',
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _passwordController,
                label: 'Kata sandi',
                hintText: 'Masukkan kata sandi',
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              if (_controller.errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _controller.errorMessage!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 14),
                ),
              ],
              const SizedBox(height: 24),
              AppButton(
                label: 'Masuk ke Aplikasi',
                icon: Icons.login_rounded,
                isLoading: _controller.isLoading,
                onPressed: _handleLogin,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  const LoginHeader(),
                  const SizedBox(height: 32),
                  _buildLoginCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

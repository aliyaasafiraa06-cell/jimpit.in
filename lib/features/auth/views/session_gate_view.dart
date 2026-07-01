import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../dashboard/views/dashboard_view.dart';
import '../controllers/auth_controller.dart';
import 'login_view.dart';

class SessionGateView extends StatefulWidget {
  const SessionGateView({super.key});

  @override
  State<SessionGateView> createState() => _SessionGateViewState();
}

class _SessionGateViewState extends State<SessionGateView> {
  final AuthController _controller = AuthController();
  late Future<bool> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _sessionFuture = _controller.checkSession();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildLoading() {
    return const Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Memeriksa sesi login...',
              style: TextStyle(color: AppColors.body, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return const Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Sesi tidak valid. Silakan login ulang.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.danger, fontSize: 14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoading();
        }

        if (snapshot.hasError) {
          return _buildError();
        }

        final isLoggedIn = snapshot.data == true;
        final profile = _controller.currentProfile;

        if (!isLoggedIn || profile == null) {
          return const LoginView();
        }

        return DashboardView(
          role: profile.role.isEmpty ? AppConstants.roleWarga : profile.role,
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/helpers/role_access_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final ProfileController _controller = ProfileController();

  @override
  void initState() {
    super.initState();
    _controller.loadProfile();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildContent() {
    if (_controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_controller.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _controller.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.danger, fontSize: 14),
          ),
        ),
      );
    }

    final profile = _controller.profile;
    if (profile == null) {
      return const SizedBox.shrink();
    }

    final warga = _controller.linkedWarga;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Profil Akun',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 28,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Informasi akun yang sedang login di aplikasi Jimpit.in.',
          style: TextStyle(color: AppColors.body, fontSize: 14),
        ),
        const SizedBox(height: 24),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoRow(label: 'Nama', value: profile.fullName),
              _InfoRow(label: 'Username', value: profile.username),
              _InfoRow(
                label: 'Role',
                value: RoleAccessHelper.roleLabel(profile.role),
              ),
              _InfoRow(
                label: 'Status',
                value: profile.isActive ? 'Aktif' : 'Tidak aktif',
              ),
            ],
          ),
        ),
        if (warga != null) ...[
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data Warga Terhubung',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                _InfoRow(label: 'Nama Warga', value: warga.nama),
                _InfoRow(label: 'Kode Warga', value: warga.kodeWarga),
                _InfoRow(
                  label: 'Nomor Rumah',
                  value: warga.nomorRumah ?? '-',
                ),
                _InfoRow(
                  label: 'RT/RW',
                  value: '${warga.rt ?? '-'} / ${warga.rw ?? '-'}',
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(title: const Text('Profil')),
          body: _buildContent(),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.body, fontSize: 14),
            ),
          ),
          const Text(': ', style: TextStyle(color: AppColors.body)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

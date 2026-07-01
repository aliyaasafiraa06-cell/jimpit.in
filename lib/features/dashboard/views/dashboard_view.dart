import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/helpers/currency_helper.dart';
import '../../../core/helpers/role_access_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/views/login_view.dart';
import '../../buku_kas/views/buku_kas_view.dart';
import '../../jimpitan/views/input_jimpitan_view.dart';
import '../../profile/views/profile_view.dart';
import '../../riwayat_jimpitan/views/riwayat_jimpitan_view.dart';
import '../../warga/views/warga_list_view.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/dashboard_menu_card.dart';
import '../widgets/summary_card.dart';

class DashboardView extends StatefulWidget {
  final String role;

  const DashboardView({super.key, required this.role});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final DashboardController _controller = DashboardController();
  final AuthController _authController = AuthController();

  bool get _isWarga => RoleAccessHelper.isWarga(widget.role);

  @override
  void initState() {
    super.initState();
    _controller.loadDashboard();
    _controller.startRealtime();
  }

  @override
  void dispose() {
    _controller.dispose();
    _authController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar dari Akun?'),
          content: const Text(
            'Anda akan keluar dari aplikasi dan kembali ke halaman login.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    await _authController.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginView()),
      (route) => false,
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppColors.onPrimary,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  RoleAccessHelper.dashboardTitle(widget.role),
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Masuk sebagai ${RoleAccessHelper.roleLabel(widget.role)}.',
                  style: const TextStyle(
                    color: AppColors.body,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ringkasan kas dan layanan utama ${AppConstants.appName}.',
                  style: const TextStyle(
                    color: AppColors.body,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryContent() {
    if (_controller.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_controller.errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: AppColors.danger, size: 32),
            const SizedBox(height: 12),
            Text(
              _controller.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger, fontSize: 14),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _controller.refresh,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    final summary = _controller.summary;

    return Column(
      children: [
        SummaryCard(
          title: 'Total Kas',
          value: CurrencyHelper.rupiah(summary.totalKas),
          icon: Icons.account_balance_wallet_outlined,
        ),
        const SizedBox(height: 12),
        SummaryCard(
          title: 'Total Pemasukan',
          value: CurrencyHelper.rupiah(summary.totalPemasukan),
          icon: Icons.trending_up,
        ),
        const SizedBox(height: 12),
        SummaryCard(
          title: 'Total Pengeluaran',
          value: CurrencyHelper.rupiah(summary.totalPengeluaran),
          icon: Icons.trending_down,
        ),
        const SizedBox(height: 12),
        SummaryCard(
          title: 'Total Jimpitan',
          value: CurrencyHelper.rupiah(summary.totalJimpitan),
          icon: Icons.savings_outlined,
        ),
        const SizedBox(height: 12),
        SummaryCard(
          title: 'Jimpitan Bulan Ini',
          value: CurrencyHelper.rupiah(summary.totalJimpitanBulanIni),
          icon: Icons.calendar_month_outlined,
        ),
        const SizedBox(height: 12),
        SummaryCard(
          title: 'Jimpitan Hari Ini',
          value: CurrencyHelper.rupiah(summary.totalJimpitanHariIni),
          icon: Icons.today_outlined,
        ),
      ],
    );
  }

  Widget _buildMenus() {
    return Column(
      children: [
        if (RoleAccessHelper.canViewBukuKas(widget.role))
          DashboardMenuCard(
            title: 'Buku Kas',
            subtitle: _isWarga
                ? 'Lihat informasi kas yang diizinkan pengurus.'
                : 'Lihat dan kelola transaksi kas.',
            icon: Icons.receipt_long_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BukuKasView(role: widget.role),
                ),
              );
            },
          ),
        if (RoleAccessHelper.canViewBukuKas(widget.role))
          const SizedBox(height: 12),
        if (RoleAccessHelper.canManageJimpitan(widget.role))
          DashboardMenuCard(
            title: 'Jimpitan',
            subtitle: 'Input jimpitan harian warga.',
            icon: Icons.qr_code_scanner_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InputJimpitanView()),
              );
            },
          ),
        if (RoleAccessHelper.canManageJimpitan(widget.role))
          const SizedBox(height: 12),
        if (RoleAccessHelper.canViewRiwayatJimpitan(widget.role))
          DashboardMenuCard(
            title: 'Riwayat Jimpitan',
            subtitle: _isWarga
                ? 'Lihat riwayat jimpitan pribadi.'
                : 'Lihat riwayat jimpitan semua warga.',
            icon: Icons.history_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RiwayatJimpitanView(role: widget.role),
                ),
              );
            },
          ),
        if (RoleAccessHelper.canViewRiwayatJimpitan(widget.role))
          const SizedBox(height: 12),
        if (RoleAccessHelper.canViewDataWarga(widget.role))
          DashboardMenuCard(
            title: 'Data Warga',
            subtitle: 'Kelola data warga lingkungan.',
            icon: Icons.people_outline,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WargaListView(role: widget.role),
                ),
              );
            },
          ),
      ],
    );
  }

  List<PopupMenuEntry<String>> _buildPopupItems() {
    return [
      PopupMenuItem<String>(
        value: 'role',
        enabled: false,
        child: Text(
          'Role: ${RoleAccessHelper.roleLabel(widget.role)}',
          style: const TextStyle(color: AppColors.body, fontSize: 13),
        ),
      ),
      const PopupMenuDivider(),
      const PopupMenuItem<String>(
        value: 'profile',
        child: Row(
          children: [
            Icon(Icons.person_outline),
            SizedBox(width: 10),
            Text('Profil'),
          ],
        ),
      ),
      const PopupMenuItem<String>(
        value: 'logout',
        child: Row(
          children: [
            Icon(Icons.logout_outlined),
            SizedBox(width: 10),
            Text('Keluar'),
          ],
        ),
      ),
    ];
  }

  Future<void> _handlePopupAction(String value) async {
    if (value == 'profile') {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileView()),
      );
      return;
    }

    if (value == 'logout') {
      await _logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            title: const Text(AppConstants.appName),
            actions: [
              IconButton(
                onPressed: _controller.refresh,
                icon: const Icon(Icons.refresh),
              ),
              PopupMenuButton<String>(
                onSelected: _handlePopupAction,
                itemBuilder: (_) => _buildPopupItems(),
                icon: const Icon(Icons.account_circle_outlined),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _controller.refresh,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildSummaryContent(),
                const SizedBox(height: 28),
                const Text(
                  'Menu Layanan',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                _buildMenus(),
                const SizedBox(height: 24),
                _buildRealtimeStatus(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRealtimeStatus() {
    final isActive = _controller.isRealtimeActive;
    final isRefreshing = _controller.isRefreshingFromRealtime;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          if (isRefreshing)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(
              isActive ? Icons.sync_outlined : Icons.sync_problem_outlined,
              color: isActive ? AppColors.success : AppColors.danger,
              size: 20,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _controller.realtimeMessage ??
                  (isActive ? 'Realtime aktif' : 'Realtime belum aktif'),
              style: const TextStyle(color: AppColors.body, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

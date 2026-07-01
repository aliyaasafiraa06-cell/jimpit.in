import 'package:flutter/material.dart';

import '../../../core/helpers/role_access_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../controllers/warga_controller.dart';
import '../models/warga_model.dart';
import '../widgets/warga_list_tile.dart';
import 'warga_form_view.dart';
import 'warga_qr_view.dart';

class WargaListView extends StatefulWidget {
  final String role;

  const WargaListView({super.key, required this.role});

  @override
  State<WargaListView> createState() => _WargaListViewState();
}

class _WargaListViewState extends State<WargaListView> {
  final WargaController _controller = WargaController();
  final TextEditingController _searchController = TextEditingController();

  bool get _canManage => RoleAccessHelper.canManageDataWarga(widget.role);
  bool get _isWarga => RoleAccessHelper.isWarga(widget.role);

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    if (_isWarga) {
      await _controller.loadCurrentUserWarga();
      return;
    }

    await _controller.loadWarga();
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({WargaModel? warga}) async {
    if (!_canManage) {
      return;
    }

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => WargaFormView(controller: _controller, warga: warga),
      ),
    );

    if (result == true) {
      await _controller.loadWarga();
    }
  }

  Future<void> _confirmNonaktifkan(WargaModel warga) async {
    if (!_canManage) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nonaktifkan Warga'),
          content: Text(
            'Yakin ingin menonaktifkan ${warga.nama}? '
            'Riwayat transaksi tetap tersimpan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Nonaktifkan'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _controller.nonaktifkanWarga(warga.id);
    }
  }

  void _openQrCode(WargaModel warga) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WargaQrView(warga: warga)),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: _controller.search,
      decoration: InputDecoration(
        hintText: 'Cari nama, kode warga, atau nomor rumah',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _searchController.clear();
                  _controller.search('');
                },
              ),
      ),
    );
  }

  Widget _buildIntroCard() {
    if (!_isWarga) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline),
      ),
      child: const Text(
        'Anda hanya dapat melihat data dan QR Code milik akun warga sendiri.',
        style: TextStyle(color: AppColors.body, fontSize: 14, height: 1.4),
      ),
    );
  }

  Widget _buildBody() {
    if (_controller.isLoading && _controller.wargaList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_controller.errorMessage != null && _controller.wargaList.isEmpty) {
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

    final wargaList = _controller.filteredWargaList;

    if (wargaList.isEmpty) {
      return const Center(
        child: Text(
          'Data warga tidak ditemukan.',
          style: TextStyle(color: AppColors.body, fontSize: 14),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadInitialData,
      child: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: wargaList.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              children: [
                _buildIntroCard(),
                if (!_isWarga)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildSearchBar(),
                  ),
              ],
            );
          }

          final warga = wargaList[index - 1];

          return WargaListTile(
            warga: warga,
            canManage: _canManage,
            onQrCode: () => _openQrCode(warga),
            onEdit: _canManage ? () => _openForm(warga: warga) : null,
            onNonaktifkan:
                _canManage ? () => _confirmNonaktifkan(warga) : null,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: BrandedAppBarTitle(title: _isWarga ? 'QR Saya' : 'Data Warga'),
            actions: [
              IconButton(
                onPressed: _loadInitialData,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: _buildBody(),
          floatingActionButton: !_canManage
              ? null
              : FloatingActionButton(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  onPressed: () => _openForm(),
                  child: const Icon(Icons.add),
                ),
        );
      },
    );
  }
}

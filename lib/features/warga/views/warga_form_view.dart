import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/warga_controller.dart';
import '../models/warga_model.dart';

class WargaFormView extends StatefulWidget {
  final WargaController controller;
  final WargaModel? warga;

  const WargaFormView({super.key, required this.controller, this.warga});

  @override
  State<WargaFormView> createState() => _WargaFormViewState();
}

class _WargaFormViewState extends State<WargaFormView> {
  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _rumahController = TextEditingController();
  final _rtController = TextEditingController();
  final _rwController = TextEditingController();
  final _alamatController = TextEditingController();

  String _status = 'aktif';
  bool _isGeneratingKode = false;

  bool get _isEdit => widget.warga != null;

  @override
  void initState() {
    super.initState();

    final warga = widget.warga;
    if (warga != null) {
      _kodeController.text = warga.kodeWarga;
      _namaController.text = warga.nama;
      _rumahController.text = warga.nomorRumah ?? '';
      _rtController.text = warga.rt ?? '';
      _rwController.text = warga.rw ?? '';
      _alamatController.text = warga.alamat ?? '';
      _status = warga.status;
    } else {
      _loadNextKodeWarga();
    }
  }

  Future<void> _loadNextKodeWarga() async {
    setState(() {
      _isGeneratingKode = true;
    });

    final kode = await widget.controller.getNextKodeWarga();

    if (!mounted) return;

    setState(() {
      if (kode.isNotEmpty && _kodeController.text.trim().isEmpty) {
        _kodeController.text = kode;
      }
      _isGeneratingKode = false;
    });
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _rumahController.dispose();
    _rtController.dispose();
    _rwController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final success = _isEdit
        ? await widget.controller.updateWarga(
            id: widget.warga!.id,
            kodeWarga: _kodeController.text,
            nama: _namaController.text,
            nomorRumah: _rumahController.text,
            rt: _rtController.text,
            rw: _rwController.text,
            alamat: _alamatController.text,
            status: _status,
          )
        : await widget.controller.addWarga(
            kodeWarga: _kodeController.text,
            nama: _namaController.text,
            nomorRumah: _rumahController.text,
            rt: _rtController.text,
            rw: _rwController.text,
            alamat: _alamatController.text,
          );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      setState(() {});
    }
  }

  Widget _buildStatusDropdown() {
    if (!_isEdit) {
      return const SizedBox.shrink();
    }

    return DropdownButtonFormField<String>(
      value: _status,
      decoration: const InputDecoration(labelText: 'Status'),
      items: const [
        DropdownMenuItem(value: 'aktif', child: Text('Aktif')),
        DropdownMenuItem(value: 'nonaktif', child: Text('Nonaktif')),
      ],
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          _status = value;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEdit ? 'Edit Warga' : 'Tambah Warga';

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: BrandedAppBarTitle(title: title)),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Lengkapi data warga sesuai kondisi terbaru.',
                style: TextStyle(color: AppColors.body, fontSize: 14),
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _kodeController,
                label: 'Kode Warga',
                hintText: _isGeneratingKode
                    ? 'Membuat kode otomatis...'
                    : 'Contoh: W004',
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _namaController,
                label: 'Nama Warga',
                hintText: 'Contoh: Budi Santoso',
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _rumahController,
                label: 'Nomor Rumah',
                hintText: 'Contoh: 04',
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _rtController,
                      label: 'RT',
                      hintText: '03',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _rwController,
                      label: 'RW',
                      hintText: '01',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _alamatController,
                label: 'Alamat',
                hintText: 'Contoh: Randukuning',
              ),
              const SizedBox(height: 16),
              _buildStatusDropdown(),
              if (widget.controller.errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  widget.controller.errorMessage!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 14),
                ),
              ],
              const SizedBox(height: 24),
              AppButton(
                label: _isEdit ? 'Simpan Perubahan' : 'Tambah Warga',
                isLoading: widget.controller.isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}

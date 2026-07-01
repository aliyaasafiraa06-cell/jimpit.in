import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/kas_controller.dart';

class TransaksiFormView extends StatefulWidget {
  final KasController controller;

  const TransaksiFormView({super.key, required this.controller});

  @override
  State<TransaksiFormView> createState() => _TransaksiFormViewState();
}

class _TransaksiFormViewState extends State<TransaksiFormView> {
  final TextEditingController _kategoriController = TextEditingController();
  final TextEditingController _nominalController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();

  String _tipe = 'pemasukan';
  DateTime _tanggal = DateTime.now();

  @override
  void dispose() {
    _kategoriController.dispose();
    _nominalController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (result == null) return;

    setState(() {
      _tanggal = result;
    });
  }

  Future<void> _submit() async {
    final success = await widget.controller.addTransaction(
      tanggal: _tanggal,
      tipe: _tipe,
      kategori: _kategoriController.text,
      nominalText: _nominalController.text,
      deskripsi: _deskripsiController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
      return;
    }

    setState(() {});
  }

  Widget _buildTypeDropdown() {
    return DropdownButtonFormField<String>(
      value: _tipe,
      decoration: const InputDecoration(labelText: 'Jenis Transaksi'),
      items: const [
        DropdownMenuItem(value: 'pemasukan', child: Text('Pemasukan')),
        DropdownMenuItem(value: 'pengeluaran', child: Text('Pengeluaran')),
      ],
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          _tipe = value;
        });
      },
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Tanggal Transaksi',
          suffixIcon: Icon(Icons.calendar_today_outlined),
        ),
        child: Text(
          _formatDate(_tanggal),
          style: const TextStyle(color: AppColors.ink, fontSize: 15),
        ),
      ),
    );
  }

  Widget _buildNominalField() {
    return TextField(
      controller: _nominalController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Nominal',
        hintText: 'Contoh: 50000',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: BrandedAppBarTitle(title: 'Tambah Transaksi')),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Form Transaksi Kas',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Catat pemasukan atau pengeluaran kas RT/RW.',
                      style: TextStyle(color: AppColors.body, fontSize: 14),
                    ),
                    const SizedBox(height: 24),
                    _buildTypeDropdown(),
                    const SizedBox(height: 16),
                    _buildDatePicker(),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _kategoriController,
                      label: 'Kategori',
                      hintText: 'Contoh: Iuran warga',
                    ),
                    const SizedBox(height: 16),
                    _buildNominalField(),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _deskripsiController,
                      label: 'Keterangan',
                      hintText: 'Opsional',
                    ),
                    if (widget.controller.formErrorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        widget.controller.formErrorMessage!,
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontSize: 14,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Simpan Transaksi',
                      isLoading: widget.controller.isSubmitting,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day-$month-${date.year}';
  }
}

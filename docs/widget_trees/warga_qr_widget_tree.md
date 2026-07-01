# Widget Tree — QR Code Warga Feature

## Feature

QR Code Warga

## Architecture

Feature-based MVC.

## Purpose

Menampilkan QR Code berdasarkan kode warga agar pengurus dapat melakukan scan saat pencatatan jimpitan.

## QR Format

JIMPITAN:{kode_warga}

Example:
JIMPITAN:W001

## Widget Tree

WargaQrView
└── Scaffold
├── AppBar
│ └── Text("QR Code Warga")
│
└── ListView
├── Text(nama_warga)
├── Text(kode_warga)
│
├── AppCard
│ └── Column
│ ├── Container
│ │ └── QrImageView
│ │ └── data: JIMPITAN:{kode_warga}
│ ├── Text("Data QR Code")
│ └── SelectableText(qrData)
│
├── AppCard
│ └── Column
│ ├── Text("Informasi Warga")
│ ├── InfoRow("Nama")
│ ├── InfoRow("Kode Warga")
│ ├── InfoRow("Nomor Rumah")
│ ├── InfoRow("RT/RW")
│ └── InfoRow("Status")
│
└── Text(keterangan penggunaan QR)

## MVC Mapping

### Model

- features/warga/models/warga_model.dart

### View

- features/warga/views/warga_qr_view.dart

### Service

- features/warga/services/qr_service.dart

### Package

- qr_flutter

## Data Flow

WargaListView
→ WargaListTile.onQrCode
→ WargaQrView(warga)
→ QrService.generateWargaQrData(kodeWarga)
→ QrImageView(data)

## Validation

- Kode warga tidak boleh kosong.
- QR data harus diawali dengan JIMPITAN:
- QR data berisi kode warga aktif.
- QR Code digunakan untuk fitur scan jimpitan.

## Acceptance Criteria

- Sistem dapat menampilkan QR Code untuk setiap warga.
- QR Code berisi kode warga valid.
- Format QR mengikuti JIMPITAN:{kode_warga}.
- QR Code dapat dibuka dari daftar warga.
- QR Code siap digunakan untuk fitur scan pada step berikutnya.

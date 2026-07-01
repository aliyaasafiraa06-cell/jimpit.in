class QrService {
  QrService._();

  static String generateWargaQrData(String kodeWarga) {
    final cleanKode = kodeWarga.trim().toUpperCase();
    return 'JIMPITAN:$cleanKode';
  }

  static bool isValidJimpitanQr(String qrData) {
    final cleanData = qrData.trim().toUpperCase();
    return cleanData.startsWith('JIMPITAN:') && cleanData.length > 9;
  }

  static String extractKodeWarga(String qrData) {
    final cleanData = qrData.trim().toUpperCase();

    if (!isValidJimpitanQr(cleanData)) {
      throw Exception('Format QR Code tidak valid.');
    }

    return cleanData.replaceFirst('JIMPITAN:', '');
  }
}

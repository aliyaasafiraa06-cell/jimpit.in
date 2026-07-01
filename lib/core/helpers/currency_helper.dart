class CurrencyHelper {
  CurrencyHelper._();

  static String rupiah(num value) {
    final isNegative = value < 0;
    final absoluteValue = value.abs().round().toString();

    final buffer = StringBuffer();
    int counter = 0;

    for (int i = absoluteValue.length - 1; i >= 0; i--) {
      buffer.write(absoluteValue[i]);
      counter++;

      if (counter == 3 && i != 0) {
        buffer.write('.');
        counter = 0;
      }
    }

    final reversed = buffer.toString().split('').reversed.join();
    return '${isNegative ? '-' : ''}Rp $reversed';
  }
}
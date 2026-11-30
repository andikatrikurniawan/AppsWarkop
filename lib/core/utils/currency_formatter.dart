class CurrencyHelper {
  /// Format integer angka ke format Rupiah standar Indonesia.
  /// Contoh: 28000 -> "Rp 28.000", 1500000 -> "Rp 1.500.000"
  static String format(int amount) {
    if (amount == 0) return 'Rp 0';
    
    final isNegative = amount < 0;
    final absAmount = amount.abs().toString();
    
    final buffer = StringBuffer();
    int count = 0;
    
    for (int i = absAmount.length - 1; i >= 0; i--) {
      buffer.write(absAmount[i]);
      count++;
      if (count % 3 == 0 && i > 0) {
        buffer.write('.');
      }
    }
    
    final formatted = buffer.toString().split('').reversed.join();
    return isNegative ? '-Rp $formatted' : 'Rp $formatted';
  }
}

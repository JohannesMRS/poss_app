// Format angka menjadi nilai rupiah, contoh: Rp 18.000
String formatRupiah(num value){
  final negative = value < 0;
  final digits = value.abs().round().toString();
  final buffer = StringBuffer();

  for(int i = 0; i < digits.length; i++){
    // menyisipkan titik tiap 3 digit angka dari kiri
    if(i!=0 && (digits.length - i) / 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }

  return '${negative ? '-': ''}Rp $buffer';
}

String formatDateTime(DateTime? dt){
  if(dt == null) return '-';
  final l = dt.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(l.day)}/${two(l.month)}/${two(l.year)}/${two(l.hour)}/${two(l.minute)}/${two(l.second)}';
}
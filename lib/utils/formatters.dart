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
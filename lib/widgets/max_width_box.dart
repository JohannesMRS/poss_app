import 'package:flutter/material.dart';


/// Membatasi lebar konten & memusatkannya — berguna di layar lebar.
class MaxWidthBox extends StatelessWidget {
  final double maxWidth;
  final Widget child;
  const MaxWidthBox({super.key, this.maxWidth = 480, required this.child});


  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

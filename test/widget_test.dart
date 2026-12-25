import 'package:flutter_test/flutter_test.dart';
import 'package:mi_promo/core/theme/app_theme.dart';

void main() {
  test('AppColors utiliza la paleta Nostalgia Moderna', () {
    expect(AppColors.primary.toARGB32(), 0xFF1E3A5F);
    expect(AppColors.secondary.toARGB32(), 0xFFD99B26);
    expect(AppColors.background.toARGB32(), 0xFFF8F6F1);
  });
}

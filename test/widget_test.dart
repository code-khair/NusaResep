import 'package:flutter_test/flutter_test.dart';
import 'package:nusaresep/utils/ingredient_scaler.dart';

void main() {
  test('scaleIngredient mengalikan jumlah bahan', () {
    expect(scaleIngredient('2 siung bawang putih', 2), '4 siung bawang putih');
    expect(scaleIngredient('1/2 sdt terasi bakar', 2), '1 sdt terasi bakar');
    expect(scaleIngredient('3 piring nasi', 0.5), '1 1/2 piring nasi');
    expect(scaleIngredient('Garam secukupnya', 3), 'Garam secukupnya');
  });
}

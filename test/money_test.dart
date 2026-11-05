import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:playshop_app/shared/utils/money.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr');
    await initializeDateFormatting('en');
  });

  test('FCFA : aucune décimale', () {
    expect(formatMoney(const Money(10000, 'XAF'), locale: 'en'), '10,000 FCFA');
  });

  test('CAD : deux décimales, entier exact', () {
    expect(formatMoney(const Money(1250, 'CAD'), locale: 'en'), '12.50 CAD');
    expect(formatMoney(const Money(5, 'CAD'), locale: 'en'), '0.05 CAD');
  });

  test('montant négatif', () {
    expect(formatMoney(const Money(-500, 'XOF'), locale: 'en'), '-500 FCFA');
  });

  test('devise inconnue refusée', () {
    expect(() => formatMoney(const Money(1, 'CNY'), locale: 'en'), throwsUnsupportedError);
  });
}

import 'package:flutter_test/flutter_test.dart';


int suggestExpiryDays(String? category) {
  if (category == null) return 7;
  
  switch (category.toLowerCase()) {
    case 'leite':
    case 'laticínios':
      return 7;
    case 'carne':
      return 3;
    case 'congelados':
      return 90;
    default:
      return 7;
  }
}

void main() {
  group('Lógica Independente de Validade', () {
    
    test('Deve sugerir 7 dias para laticínios (leite)', () {
      final days = suggestExpiryDays('leite');
      expect(days, 7);
    });

    test('Deve sugerir 3 dias para carne', () {
      final days = suggestExpiryDays('carne');
      expect(days, 3);
    });

    test('Cálculo de data deve somar os dias corretamente', () {
      final now = DateTime(2024, 1, 1); 
      final daysToAdd = 7;
      final result = now.add(Duration(days: daysToAdd));
      
      expect(result.year, 2024);
      expect(result.month, 1);
      expect(result.day, 8); 
    });

    test('Deve retornar 7 dias por defeito se a categoria for nula ou desconhecida', () {
      expect(suggestExpiryDays(null), 7);
      expect(suggestExpiryDays('produto_estranho'), 7);
    });
  });
}
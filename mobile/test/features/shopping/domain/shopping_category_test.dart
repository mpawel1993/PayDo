import 'package:flutter_test/flutter_test.dart';
import 'package:paydo/features/shopping/domain/shopping_category.dart';
import 'package:paydo/features/shopping/domain/shopping_error.dart';

import '../../../support/builders/shopping_category_builder.dart';

void main() {
  test('validateName() trims and rejects blank or too long names', () {
    expect(ShoppingCategory.validateName('  Car  '), 'Car');
    expect(ShoppingCategory.validateName('a' * ShoppingCategory.maxNameLength), 'a' * 40);
    expect(() => ShoppingCategory.validateName('   '), throwsA(isA<EmptyShoppingName>()));
    expect(() => ShoppingCategory.validateName('a' * 41), throwsA(isA<ShoppingNameTooLong>().having((e) => e.maxLength, 'maxLength', 40)));
  });

  test('value equality', () {
    expect(ShoppingCategoryBuilder().build(), ShoppingCategoryBuilder().build());
    expect(ShoppingCategoryBuilder().build().hashCode, ShoppingCategoryBuilder().build().hashCode);
    expect(ShoppingCategoryBuilder().build(), isNot(ShoppingCategoryBuilder().withColor(CategoryColor.sky).build()));
    expect(ShoppingCategoryBuilder().preset(CategoryPreset.home).build(), isNot(ShoppingCategoryBuilder().build()));
  });

  test('there are eight different colours and four seeded categories', () {
    expect(CategoryColor.values, hasLength(8));
    expect(CategoryPreset.values, [CategoryPreset.groceries, CategoryPreset.drugstore, CategoryPreset.home, CategoryPreset.other]);
  });
}

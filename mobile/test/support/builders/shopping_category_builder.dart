import 'package:paydo/features/shopping/domain/shopping_category.dart';

final class ShoppingCategoryBuilder {
  int _id = 1;
  String? _name = 'Car';
  CategoryPreset? _preset;
  CategoryColor _color = CategoryColor.emerald;

  ShoppingCategoryBuilder withId(int id) => this.._id = id;

  ShoppingCategoryBuilder withName(String name) => this.._name = name;

  /// A seeded category that was never renamed.
  ShoppingCategoryBuilder preset(CategoryPreset preset) => this
    .._preset = preset
    .._name = null;

  ShoppingCategoryBuilder withColor(CategoryColor color) => this.._color = color;

  ShoppingCategory build() => ShoppingCategory(id: _id, name: _name, preset: _preset, color: _color);
}

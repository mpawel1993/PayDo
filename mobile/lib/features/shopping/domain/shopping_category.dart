import 'shopping_error.dart';

/// Colour of a category's list; each category has a different one.
enum CategoryColor { emerald, sky, orange, violet, pink, yellow, red, slate }

/// Categories seeded on install; their name follows the app language until the user renames them.
enum CategoryPreset { groceries, drugstore, home, other }

final class ShoppingCategory {
  const ShoppingCategory({required this.id, this.name, this.preset, required this.color}) : assert(name != null || preset != null);

  static const maxNameLength = 40;

  final int id;

  /// Null for a seeded category that was never renamed: shown as its [preset].
  final String? name;
  final CategoryPreset? preset;
  final CategoryColor color;

  static String validateName(String name) => validateShoppingName(name, maxNameLength);

  @override
  bool operator ==(Object other) =>
      other is ShoppingCategory && other.id == id && other.name == name && other.preset == preset && other.color == color;

  @override
  int get hashCode => Object.hash(id, name, preset, color);

  @override
  String toString() => 'ShoppingCategory($id, $name, $preset, $color)';
}

/// Trimmed [name]; throws when blank or longer than [maxLength].
String validateShoppingName(String name, int maxLength) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) throw const EmptyShoppingName();
  if (trimmed.length > maxLength) throw ShoppingNameTooLong(maxLength);
  return trimmed;
}

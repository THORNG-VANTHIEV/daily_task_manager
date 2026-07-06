/// Pure domain Category entity.
class CategoryEntity {
  final int? id;
  final String name;

  const CategoryEntity({this.id, required this.name});

  CategoryEntity copyWith({int? id, String? name}) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

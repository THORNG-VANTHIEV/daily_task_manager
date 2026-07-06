import '../../app/constants/app_constants.dart';
import '../../domain/entities/category_entity.dart';

/// Data Transfer Object for the categories SQLite table.
class CategoryModel extends CategoryEntity {
  const CategoryModel({super.id, required super.name});

  factory CategoryModel.fromEntity(CategoryEntity entity) =>
      CategoryModel(id: entity.id, name: entity.name);

  factory CategoryModel.fromMap(Map<String, dynamic> map) => CategoryModel(
        id: map['id'] as int?,
        name: map['name'] as String,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
      };

  static String get table => AppConstants.categoriesTable;
}

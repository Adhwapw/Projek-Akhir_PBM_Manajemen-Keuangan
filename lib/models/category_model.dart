class CategoryModel {
  final String id;
  final String name;
  final String type;
  final String iconName;

  CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconName,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'].toString(),
      name: json['name'],
      type: json['type'],
      iconName: json['icon_name'] ?? 'category',
    );
  }
}
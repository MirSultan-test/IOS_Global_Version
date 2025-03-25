class IconCategoryModelClass {
  final int id;
  final String allIconsCategoris;

  IconCategoryModelClass({required this.id, required this.allIconsCategoris});

  factory IconCategoryModelClass.fromJson(Map<String, dynamic> json) {
    return IconCategoryModelClass(
      id: json['id'] as int,
      allIconsCategoris: json['allIconsCategoris'] as String,
    );
  }
}
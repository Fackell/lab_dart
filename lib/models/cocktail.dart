class Cocktail {
  final int id;
  final String name;
  final String category;
  final bool alcoholic;

  Cocktail({
    required this.id,
    required this.name,
    required this.category,
    required this.alcoholic,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'alcoholic': alcoholic,
      };

  factory Cocktail.fromJson(Map<String, dynamic> json) => Cocktail(
        id: json['id'] as int,
        name: json['name'] as String? ?? 'Без назви',
        category: json['category'] as String? ?? 'Інше',
        alcoholic: json['alcoholic'] as bool? ?? false,
      );

  @override
  String toString() =>
      '#$id $name [$category], ${alcoholic ? 'алкогольний' : 'безалкогольний'}';
}
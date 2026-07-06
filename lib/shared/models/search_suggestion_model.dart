class SearchSuggestionModel {
  final String type;
  final String title;
  final String subtitle;
  final String? image;
  final String slug;

  SearchSuggestionModel({
    required this.type,
    required this.title,
    required this.subtitle,
    this.image,
    required this.slug,
  });

  factory SearchSuggestionModel.fromJson(Map<String, dynamic> json) {
    return SearchSuggestionModel(
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      image: json['image'],
      slug: json['slug'] ?? '',
    );
  }
}

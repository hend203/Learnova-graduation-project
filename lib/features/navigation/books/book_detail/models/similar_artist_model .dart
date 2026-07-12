class SimilarArtistModel {
  final int id;
  final String name;
  final String image;
  final String role;

  SimilarArtistModel({
    required this.id,
    required this.name,
    required this.image,
    required this.role,
  });

  factory SimilarArtistModel.fromJson(Map<String, dynamic> json) {
    return SimilarArtistModel(
      id: json['id'],
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      role: json['role'] ?? '',
    );
  }
}

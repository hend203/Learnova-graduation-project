class TopicModel {
  final String id;
  final String name;
  final String image;

  TopicModel({required this.id, required this.name, required this.image});

  factory TopicModel.fromJson(Map<String, dynamic> json) {
    return TopicModel(
      id: json['id'].toString(),
      name: json['name'],
      image: json['image'] ?? '',
    );
  }
}

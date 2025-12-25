class NewsModel {
  final String id;
  final String title;
  final String description;
  final String url;
  final String imageUrl;
  final String source;
  final DateTime publishedAt;

  NewsModel({
    required this.id,
    required this.title,
    required this.description,
    required this.url,
    required this.imageUrl,
    required this.source,
    required this.publishedAt,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      id: json['guid'] ?? json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title'] ?? '',
      description: json['description'] ?? json['body'] ?? '',
      url: json['url'] ?? json['link'] ?? '',
      imageUrl: json['imageurl'] ?? json['thumb_2x'] ?? '',
      source: json['source'] ?? json['source_info']?['name'] ?? 'Unknown',
      publishedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['published_on'] ?? json['publishedAt'] ?? DateTime.now().millisecondsSinceEpoch ~/ 1000) * 1000,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'url': url,
      'imageUrl': imageUrl,
      'source': source,
      'publishedAt': publishedAt.toIso8601String(),
    };
  }
}

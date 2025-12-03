class News {
  final String title;
  final String? urlToImage;
  final String url;

  News({required this.title, this.urlToImage, required this.url});

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      title: json['title'] ?? 'Tanpa Judul',
      urlToImage: json['urlToImage'], // Bisa null
      url: json['url'] ?? '',
    );
  }
}

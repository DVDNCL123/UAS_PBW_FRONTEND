class Medicine {
  final int id;
  final String name;
  final String description;
  final int price;
  final String? image; // Bisa null kalau tidak ada gambar

  Medicine({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.image,
  });

  // Fungsi untuk mengubah JSON dari Laravel menjadi Object Dart
  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      // Kadang API kirim string, kita paksa jadi int biar aman
      price: int.parse(json['price'].toString()),
      image: json['image'],
    );
  }
}

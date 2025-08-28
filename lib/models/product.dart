class Product {
  final String id;
  final String name;
  final String type; // product or material
  final double costPrice;
  final double sellPrice;
  final String imageUrl;
  final String createdAt;
  final String updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.type,
    required this.costPrice,
    required this.sellPrice,
    required this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromRow(List<dynamic> row) {
    return Product(
      id: row[0]?.toString() ?? "",
      name: row[1]?.toString() ?? "",
      type: row[2]?.toString() ?? "",
      costPrice: double.tryParse(row[3]?.toString() ?? "0") ?? 0,
      sellPrice: double.tryParse(row[4]?.toString() ?? "0") ?? 0,
      imageUrl: row[5]?.toString() ?? "",
      createdAt: row[6]?.toString() ?? "",
      updatedAt: row[7]?.toString() ?? "",
    );
  }
}

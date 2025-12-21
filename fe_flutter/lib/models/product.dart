class Product {
  final int id;
  final String name;
  final String sku;
  final double sellPrice;
  final double costPrice;
  final int stock;
  final bool active;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.sellPrice,
    required this.costPrice,
    required this.stock,
    required this.active,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      sku: json['sku'],
      sellPrice: double.parse(json['sell_price'].toString()),
      costPrice: double.parse(json['cost_price'].toString()),
      stock: json['stock'],
      active: json['active'] == 1 || json['active'] == true,
    );
  }
}

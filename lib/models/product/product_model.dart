class Product {
  final int? id;
  final String name;
  final double price;
  final int stock;
  final int? warehouseId;
  final String? warehouseName;
  final DateTime? createdAt;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.warehouseId,
    this.warehouseName,
    this.createdAt,
  });


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'stock': stock,
      'warehouse_id': warehouseId,
      'warehouse_name': warehouseName,
      'created_at': createdAt?.toIso8601String(),
    };
  }

 
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      stock: (map['stock'] ?? 0).toInt(),
      warehouseId: map['warehouse_id']?.toInt(),
      warehouseName: map['warehouse_name'],
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at']) 
          : null,
    );
  }

  Product copyWith({
    int? id,
    String? name,
    double? price,
    int? stock,
    int? warehouseId,
    String? warehouseName,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      warehouseId: warehouseId ?? this.warehouseId,
      warehouseName: warehouseName ?? this.warehouseName,
      createdAt: createdAt ?? this.createdAt,
    );
  }


  bool get isInStock => stock > 0;

  String get stockStatus {
    if (stock == 0) return 'Out of Stock';
    if (stock < 10) return 'Low Stock';
    return 'In Stock';
  }

  @override
  String toString() {
    return 'Product(id: $id, name: $name, price: $price, stock: $stock, warehouseId: $warehouseId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product &&
        other.id == id &&
        other.name == name &&
        other.price == price &&
        other.stock == stock;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode ^ price.hashCode ^ stock.hashCode;
  }
}

class Invoice {
  final int? id;
  final String invoiceNumber;
  final int customerId;
  final String customerName;
  final double subtotal;
  final double tax;
  final double grandTotal;
  final String paymentMethod;
  final String status;
  final DateTime? createdAt;

  Invoice({
    this.id,
    required this.invoiceNumber,
    required this.customerId,
    required this.customerName,
    required this.subtotal,
    required this.tax,
    required this.grandTotal,
    required this.paymentMethod,
    required this.status,
    this.createdAt,
  });

 
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_number': invoiceNumber,
      'customer_id': customerId,
      'customer_name': customerName,
      'subtotal': subtotal,
      'tax': tax,
      'grand_total': grandTotal,
      'payment_method': paymentMethod,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
    };
  }


  factory Invoice.fromMap(Map<String, dynamic> map) {
    return Invoice(
      id: map['id']?.toInt(),
      invoiceNumber: map['invoice_number'] ?? '',
      customerId: (map['customer_id'] ?? 0).toInt(),
      customerName: map['customer_name'] ?? '',
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      tax: (map['tax'] ?? 0.0).toDouble(),
      grandTotal: (map['grand_total'] ?? 0.0).toDouble(),
      paymentMethod: map['payment_method'] ?? 'cash',
      status: map['status'] ?? 'pending',
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at']) 
          : null,
    );
  }


  Invoice copyWith({
    int? id,
    String? invoiceNumber,
    int? customerId,
    String? customerName,
    double? subtotal,
    double? tax,
    double? grandTotal,
    String? paymentMethod,
    String? status,
    DateTime? createdAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      grandTotal: grandTotal ?? this.grandTotal,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }


  bool get isPaid => status == 'paid';


  bool get isPending => status == 'pending';


  String get statusDisplay {
    switch (status) {
      case 'paid':
        return 'Paid';
      case 'pending':
        return 'Pending';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  @override
  String toString() {
    return 'Invoice(id: $id, invoiceNumber: $invoiceNumber, customerName: $customerName, grandTotal: $grandTotal, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Invoice &&
        other.id == id &&
        other.invoiceNumber == invoiceNumber &&
        other.customerId == customerId;
  }

  @override
  int get hashCode {
    return id.hashCode ^ invoiceNumber.hashCode ^ customerId.hashCode;
  }
}

class InvoiceItem {
  final int? id;
  final int invoiceId;
  final int productId;
  final String productName;
  final double price;
  final int quantity;
  final double total;

  InvoiceItem({
    this.id,
    required this.invoiceId,
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.total,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'product_id': productId,
      'product_name': productName,
      'price': price,
      'quantity': quantity,
      'total': total,
    };
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      id: map['id']?.toInt(),
      invoiceId: (map['invoice_id'] ?? 0).toInt(),
      productId: (map['product_id'] ?? 0).toInt(),
      productName: map['product_name'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      quantity: (map['quantity'] ?? 0).toInt(),
      total: (map['total'] ?? 0.0).toDouble(),
    );
  }


  InvoiceItem copyWith({
    int? id,
    int? invoiceId,
    int? productId,
    String? productName,
    double? price,
    int? quantity,
    double? total,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      total: total ?? this.total,
    );
  }

  @override
  String toString() {
    return 'InvoiceItem(id: $id, invoiceId: $invoiceId, productName: $productName, quantity: $quantity, total: $total)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InvoiceItem &&
        other.id == id &&
        other.invoiceId == invoiceId &&
        other.productId == productId;
  }

  @override
  int get hashCode {
    return id.hashCode ^ invoiceId.hashCode ^ productId.hashCode;
  }
}

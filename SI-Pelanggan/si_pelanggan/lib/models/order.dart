import 'package:si_pelanggan/models/product.dart';

class OrderItem {
  OrderItem({
    required this.product,
    required this.quantity,
    required this.pricePerUnit,
  });

  final Product product;
  int quantity;
  final double pricePerUnit;

  double get subtotal => quantity * pricePerUnit;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      pricePerUnit: double.tryParse(json['pricePerUnit']?.toString() ?? json['price_per_unit']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'price_per_unit': pricePerUnit,
    };
  }
}

class Order {
  Order({
    required this.id,
    required this.memberId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.orderDate,
    required this.deliveryAddress,
    required this.phoneNumber,
    required this.notes,
  });

  final String id;
  final String memberId;
  final List<OrderItem> items;
  final double totalAmount;
  final String status; // pending, confirmed, shipped, delivered, cancelled
  final DateTime orderDate;
  final String deliveryAddress;
  final String phoneNumber;
  final String notes;

  factory Order.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>?)
            ?.map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
            .toList() ??
        [];

    return Order(
      id: json['id']?.toString() ?? '',
      memberId: json['memberId']?.toString() ?? json['member_id']?.toString() ?? '',
      items: itemsList,
      totalAmount: double.tryParse(json['totalAmount']?.toString() ?? json['total_amount']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? 'pending',
      orderDate: DateTime.tryParse(json['orderDate']?.toString() ?? json['order_date']?.toString() ?? '') ?? DateTime.now(),
      deliveryAddress: json['deliveryAddress']?.toString() ?? json['delivery_address']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? json['phone_number']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'member_id': memberId,
      'items': items.map((item) => item.toJson()).toList(),
      'total_amount': totalAmount,
      'status': status,
      'order_date': orderDate.toIso8601String(),
      'delivery_address': deliveryAddress,
      'phone_number': phoneNumber,
      'notes': notes,
    };
  }

  Order copyWith({
    String? id,
    String? memberId,
    List<OrderItem>? items,
    double? totalAmount,
    String? status,
    DateTime? orderDate,
    String? deliveryAddress,
    String? phoneNumber,
    String? notes,
  }) {
    return Order(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      orderDate: orderDate ?? this.orderDate,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      notes: notes ?? this.notes,
    );
  }
}

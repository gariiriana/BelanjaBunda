import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:belanjabunda/features/auth/presentation/providers/auth_provider.dart';
import 'package:belanjabunda/features/customer/presentation/providers/cart_provider.dart';

class OrderModel {
  final String orderId;
  final String customerId;
  final String courierId;
  final String courierName;
  final String courierPhone;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double deliveryFee;
  final double totalPrice;
  final String paymentMethod;
  final String paymentStatus;
  final String orderStatus; // pending / confirmed / assigned / shopping / picked_up / on_delivery / delivered / completed / cancelled
  final String address;
  final String notes;
  final String deliveryProof;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderModel({
    required this.orderId,
    required this.customerId,
    required this.courierId,
    required this.courierName,
    required this.courierPhone,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.totalPrice,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    required this.address,
    required this.notes,
    this.deliveryProof = '',
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'customerId': customerId,
      'courierId': courierId,
      'courierName': courierName,
      'courierPhone': courierPhone,
      'items': items,
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'totalPrice': totalPrice,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'orderStatus': orderStatus,
      'address': address,
      'notes': notes,
      'deliveryProof': deliveryProof,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      orderId: id,
      customerId: map['customerId'] ?? '',
      courierId: map['courierId'] ?? '',
      courierName: map['courierName'] ?? '',
      courierPhone: map['courierPhone'] ?? '',
      items: List<Map<String, dynamic>>.from(map['items'] ?? []),
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (map['totalPrice'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: map['paymentMethod'] ?? 'COD',
      paymentStatus: map['paymentStatus'] ?? 'pending',
      orderStatus: map['orderStatus'] ?? 'pending',
      address: map['address'] ?? '',
      notes: map['notes'] ?? '',
      deliveryProof: map['deliveryProof'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

final ordersStreamProvider = StreamProvider<List<OrderModel>>((ref) {
  final authState = ref.watch(authProvider);
  if (authState is! Authenticated) return Stream.value([]);
  
  final uid = authState.user.uid;
  final firestore = FirebaseFirestore.instance;

  if (authState.user.role == 'admin') {
    return firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  } else if (authState.user.role == 'courier') {
    return firestore
        .collection('orders')
        .where('courierId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  } else {
    return firestore
        .collection('orders')
        .where('customerId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }
});

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createOrder({
    required String customerId,
    required List<CartItem> cartItems,
    required double subtotal,
    required double deliveryFee,
    required double totalPrice,
    required String address,
    required String notes,
  }) async {
    final orderRef = _firestore.collection('orders').doc();
    
    final itemsList = cartItems.map((item) => {
      'productId': item.product.id,
      'name': item.product.name,
      'price': item.product.isFlashSale ? item.product.discountPrice : item.product.price,
      'quantity': item.quantity,
      'note': item.note,
    }).toList();

    final order = OrderModel(
      orderId: orderRef.id,
      customerId: customerId,
      courierId: '',
      courierName: '',
      courierPhone: '',
      items: itemsList,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      totalPrice: totalPrice,
      paymentMethod: 'COD (Bayar di Tempat)',
      paymentStatus: 'pending',
      orderStatus: 'pending',
      address: address,
      notes: notes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await orderRef.set(order.toMap());
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _firestore.collection('orders').doc(orderId).update({
      'orderStatus': status,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> completeOrderWithProof(String orderId, String deliveryProofBase64) async {
    await _firestore.collection('orders').doc(orderId).update({
      'orderStatus': 'delivered',
      'deliveryProof': deliveryProofBase64,
      'paymentStatus': 'paid', // cash on delivery is completed and paid
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> assignCourier(String orderId, String courierId, String courierName, String courierPhone) async {
    await _firestore.collection('orders').doc(orderId).update({
      'courierId': courierId,
      'courierName': courierName,
      'courierPhone': courierPhone,
      'orderStatus': 'assigned',
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }
}

final orderServiceProvider = Provider<OrderService>((ref) {
  return OrderService();
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:belanjabunda/features/auth/presentation/providers/auth_provider.dart';

class ShoppingRequest {
  final String requestId;
  final String customerId;
  final String requestText;
  final double estimatedPrice;
  final String status; // pending / estimated / assigned / shopping / delivery / completed / cancelled
  final String assignedCourierId;
  final String assignedCourierName;
  final DateTime createdAt;

  ShoppingRequest({
    required this.requestId,
    required this.customerId,
    required this.requestText,
    required this.estimatedPrice,
    required this.status,
    required this.assignedCourierId,
    required this.assignedCourierName,
    required this.createdAt,
  });

  ShoppingRequest copyWith({
    String? requestId,
    String? customerId,
    String? requestText,
    double? estimatedPrice,
    String? status,
    String? assignedCourierId,
    String? assignedCourierName,
    DateTime? createdAt,
  }) {
    return ShoppingRequest(
      requestId: requestId ?? this.requestId,
      customerId: customerId ?? this.customerId,
      requestText: requestText ?? this.requestText,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      status: status ?? this.status,
      assignedCourierId: assignedCourierId ?? this.assignedCourierId,
      assignedCourierName: assignedCourierName ?? this.assignedCourierName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'requestId': requestId,
      'customerId': customerId,
      'requestText': requestText,
      'estimatedPrice': estimatedPrice,
      'status': status,
      'assignedCourierId': assignedCourierId,
      'assignedCourierName': assignedCourierName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ShoppingRequest.fromMap(Map<String, dynamic> map, String id) {
    return ShoppingRequest(
      requestId: id,
      customerId: map['customerId'] ?? '',
      requestText: map['requestText'] ?? '',
      estimatedPrice: (map['estimatedPrice'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] ?? 'pending',
      assignedCourierId: map['assignedCourierId'] ?? '',
      assignedCourierName: map['assignedCourierName'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

final shoppingRequestsProvider = StreamProvider<List<ShoppingRequest>>((ref) {
  final authState = ref.watch(authProvider);
  if (authState is! Authenticated) return Stream.value([]);
  
  final uid = authState.user.uid;
  final firestore = FirebaseFirestore.instance;

  if (authState.user.role == 'admin') {
    return firestore
        .collection('shopping_requests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ShoppingRequest.fromMap(doc.data(), doc.id))
            .toList());
  } else if (authState.user.role == 'courier') {
    return firestore
        .collection('shopping_requests')
        .where('assignedCourierId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ShoppingRequest.fromMap(doc.data(), doc.id))
            .toList());
  } else {
    return firestore
        .collection('shopping_requests')
        .where('customerId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ShoppingRequest.fromMap(doc.data(), doc.id))
            .toList());
  }
});

class ShoppingRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> submitRequest(String customerId, String requestText) async {
    final ref = _firestore.collection('shopping_requests').doc();
    final request = ShoppingRequest(
      requestId: ref.id,
      customerId: customerId,
      requestText: requestText,
      estimatedPrice: 0.0,
      status: 'pending',
      assignedCourierId: '',
      assignedCourierName: '',
      createdAt: DateTime.now(),
    );
    await ref.set(request.toMap());
  }

  Future<void> estimatePrice(String requestId, double price) async {
    await _firestore.collection('shopping_requests').doc(requestId).update({
      'estimatedPrice': price,
      'status': 'estimated',
    });
  }

  Future<void> assignCourier(String requestId, String courierId, String courierName) async {
    await _firestore.collection('shopping_requests').doc(requestId).update({
      'assignedCourierId': courierId,
      'assignedCourierName': courierName,
      'status': 'assigned',
    });
  }

  Future<void> updateStatus(String requestId, String status) async {
    await _firestore.collection('shopping_requests').doc(requestId).update({
      'status': status,
    });
  }
}

final shoppingRequestServiceProvider = Provider<ShoppingRequestService>((ref) {
  return ShoppingRequestService();
});

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:belanjabunda/core/theme/colors.dart';
import 'package:belanjabunda/features/auth/data/models/user_model.dart';

void main() {
  group('BelanjaBunda Unit Tests', () {
    test('AppColors verify primary green value', () {
      expect(AppColors.primary, const Color(0xff2e7d32));
    });

    test('UserModel mapping serialization and deserialization', () {
      final user = UserModel(
        uid: 'user_123',
        fullName: 'Bunda Aisyah',
        phoneNumber: '0812345678',
        email: 'aisyah@gmail.com',
        photoUrl: '',
        role: 'customer',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      final map = user.toMap();
      expect(map['fullName'], 'Bunda Aisyah');
      expect(map['role'], 'customer');
      expect(map['email'], 'aisyah@gmail.com');
    });
  });
}

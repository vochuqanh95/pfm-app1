import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfm_app/features/common/models/models.dart';

void main() {
  test('Wallet toMap/fromMap round trip', () {
    final wallet = Wallet(
      walletId: 'w1',
      userId: 'user',
      groupId: null,
      name: 'Cash',
      type: 'cash',
      currency: 'USD',
      openingBalance: 100,
      balance: 80,
      archived: false,
      createdAt: DateTime.utc(2024, 1, 1),
      updatedAt: DateTime.utc(2024, 1, 2),
    );

    final map = wallet.toMap();
    final clone = Wallet.fromMap({
      ...map,
      'created_at': Timestamp.fromDate(wallet.createdAt),
      'updated_at': Timestamp.fromDate(wallet.updatedAt),
    });

    expect(clone.walletId, wallet.walletId);
    expect(clone.name, wallet.name);
    expect(clone.balance, wallet.balance);
    expect(clone.userId, wallet.userId);
  });
}

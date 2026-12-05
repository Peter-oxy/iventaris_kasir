import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventaris_kasir/models/item_model.dart';
import 'package:inventaris_kasir/models/product_model.dart';
import 'package:inventaris_kasir/providers/view_state.dart';

void main() {
  group('Unit test model dan helper', () {
    test('rupiah() memformat angka dengan titik ribuan', () {
      expect(rupiah(0), 'Rp 0');
      expect(rupiah(15000), 'Rp 15.000');
      expect(rupiah(1234567), 'Rp 1.234.567');
    });

    test('ItemModel.toMap() menyimpan createdAt sebagai Timestamp', () {
      final date = DateTime(2026, 11, 1, 10, 30);
      final item = ItemModel(
        id: 'abc',
        name: 'Gula',
        stock: 10,
        price: 15000,
        createdAt: date,
        uid: 'user1',
      );

      final map = item.toMap();

      expect(map['name'], 'Gula');
      expect(map['stock'], 10);
      expect(map['price'], 15000);
      expect(map['uid'], 'user1');
      expect(map['createdAt'], isA<Timestamp>());
      expect(
        (map['createdAt'] as Timestamp).millisecondsSinceEpoch,
        date.millisecondsSinceEpoch,
      );
    });

    test(
      'ProductModel.fromJson() memakai nilai default untuk field kosong',
      () {
        final p = ProductModel.fromJson({'id': 7});

        expect(p.id, 7);
        expect(p.title, '');
        expect(p.brand, '-');
        expect(p.price, 0);
        expect(p.thumbnail, '');
      },
    );

    test('ViewState memiliki 4 status', () {
      expect(ViewState.values, [
        ViewState.loading,
        ViewState.loaded,
        ViewState.error,
        ViewState.empty,
      ]);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:inventaris_kasir/providers/api_provider.dart';
import 'package:inventaris_kasir/providers/view_state.dart';

import 'fake_api_service.dart';

void main() {
  group('ApiProvider (ViewState)', () {
    test('state awal adalah loading', () {
      final provider = ApiProvider(service: const FakeApiService());
      expect(provider.state, ViewState.loading);
    });

    test(
      'fetchProducts berhasil -> loaded dan notifyListeners 2 kali',
      () async {
        final provider = ApiProvider(
          service: FakeApiService(products: [sampleProduct()]),
        );
        var notified = 0;
        provider.addListener(() => notified++);

        await provider.fetchProducts();

        expect(provider.state, ViewState.loaded);
        expect(provider.products.length, 1);
        expect(notified, 2); // loading lalu hasil akhir
      },
    );

    test('fetchProducts data kosong -> empty', () async {
      final provider = ApiProvider(service: const FakeApiService());

      await provider.fetchProducts();

      expect(provider.state, ViewState.empty);
      expect(provider.products, isEmpty);
    });

    test('fetchProducts gagal -> error dengan pesan ramah', () async {
      final provider = ApiProvider(
        service: const FakeApiService(
          errorMessage: 'Tidak ada koneksi internet.',
        ),
      );

      await provider.fetchProducts();

      expect(provider.state, ViewState.error);
      expect(provider.errorMessage, 'Tidak ada koneksi internet.');
    });

    test('fetchDetail berhasil -> detailState loaded', () async {
      final provider = ApiProvider(
        service: FakeApiService(
          products: [sampleProduct(id: 3, title: 'Minyak')],
        ),
      );

      await provider.fetchDetail(3);

      expect(provider.detailState, ViewState.loaded);
      expect(provider.detail?.title, 'Minyak');
    });
  });
}

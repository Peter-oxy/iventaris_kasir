import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventaris_kasir/providers/api_provider.dart';
import 'package:inventaris_kasir/screens/api_list_screen.dart';
import 'package:provider/provider.dart';

import 'fake_api_service.dart';

Widget _buildApp(FakeApiService service) {
  return ChangeNotifierProvider(
    create: (_) => ApiProvider(service: service),
    child: const MaterialApp(home: ApiListScreen()),
  );
}

void main() {
  testWidgets('ApiListScreen menampilkan empty state saat data kosong', (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp(const FakeApiService()));
    await tester.pumpAndSettle();

    expect(find.text('Harga Pasar'), findsOneWidget);
    expect(find.text('Data produk kosong'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('ApiListScreen menampilkan error, snackbar, dan tombol Retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildApp(
        const FakeApiService(errorMessage: 'Tidak ada koneksi internet.'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat data'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget); // aksi di snackbar
  });
}

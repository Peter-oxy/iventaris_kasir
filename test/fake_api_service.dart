import 'package:inventaris_kasir/models/product_model.dart';
import 'package:inventaris_kasir/services/api_service.dart';

/// ApiService palsu untuk testing (tanpa internet).
class FakeApiService implements ApiService {
  const FakeApiService({this.products = const [], this.errorMessage});

  final List<ProductModel> products;
  final String? errorMessage;

  @override
  Future<List<ProductModel>> getProducts({int limit = 30}) async {
    if (errorMessage != null) throw Exception(errorMessage);
    return products;
  }

  @override
  Future<ProductModel> getProduct(int id) async {
    if (errorMessage != null) throw Exception(errorMessage);
    return products.firstWhere((p) => p.id == id);
  }
}

ProductModel sampleProduct({int id = 1, String title = 'Beras 5 Kg'}) {
  return ProductModel(
    id: id,
    title: title,
    description: 'Beras premium',
    category: 'groceries',
    brand: 'Warung',
    price: 10.5,
    rating: 4.5,
    thumbnail: '',
  );
}

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models/banner_model.dart';
import 'models/category_model.dart';
import 'models/product_model.dart';
import 'models/product_detail_model.dart';

class AssetRepository {
  Future<List<BannerModel>> loadBanners() async {
    final s = await rootBundle.loadString('assets/data/banners.json');
    final list = json.decode(s) as List<dynamic>;
    return list.map((e) => BannerModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<CategoryModel>> loadCategories() async {
    final s = await rootBundle.loadString('assets/data/categories.json');
    final list = json.decode(s) as List<dynamic>;
    return list.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<ProductModel>> loadProducts() async {
    final s = await rootBundle.loadString('assets/data/products.json');
    final list = json.decode(s) as List<dynamic>;
    return list.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ProductDetailModel> loadProductDetail(int id) async {
    // product_details.json in this workspace contains a single product object; in more
    // advanced setup this could be a map or per-product files. We'll read and if the id
    // matches return it; otherwise throw.
    final s = await rootBundle.loadString('assets/data/product_details.json');
    final jsonObj = json.decode(s) as Map<String, dynamic>;
    if ((jsonObj['id'] as int) == id) {
      return ProductDetailModel.fromJson(jsonObj);
    }
    throw Exception('Product detail for id $id not found in assets');
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'models/banner_model.dart';
import 'models/category_model.dart';
import 'models/product_model.dart';

class ApiRepository {
  final String base = 'https://ivadesigntech.com/lepakshi/api';

  Future<List<BannerModel>> fetchBanners() async {
  final url = Uri.parse('$base/Banners/bannerList');
    final res = await http.get(url);
      if (res.statusCode != 200) {
        return [];
      }
    final jsonObj = json.decode(res.body) as Map<String, dynamic>;
    if (jsonObj['status'] != true) return [];
    final data = jsonObj['data'] as List<dynamic>? ?? [];
    return data.map((e) {
      final m = e as Map<String, dynamic>;
      final id = int.tryParse(m['banner_id']?.toString() ?? '') ?? 0;
      final title = m['title']?.toString() ?? '';
      final imagePath = m['image_path']?.toString() ?? '';
      final imageName = m['image_name']?.toString() ?? '';
      // If the API only returns a directory path (image_name empty) treat as no image
      String image = '';
      if (imageName.isNotEmpty) {
        image = imagePath.endsWith('/') ? '$imagePath$imageName' : imagePath;
      }
      return BannerModel(id: id, image: image, title: title);
    }).toList();
  }

  Future<List<CategoryModel>> fetchCategories() async {
  final url = Uri.parse('$base/Categories/categoryList');
    final res = await http.get(url);
    if (res.statusCode != 200) return [];
    final jsonObj = json.decode(res.body) as Map<String, dynamic>;
    if (jsonObj['status'] != true) return [];
    final data = jsonObj['data'] as List<dynamic>? ?? [];
    return data.map((e) {
      final m = e as Map<String, dynamic>;
      final id = int.tryParse(m['category_id']?.toString() ?? '') ?? 0;
      final name = m['title']?.toString() ?? '';
      final imagePath = m['image_path']?.toString() ?? '';
      final imageName = m['image_name']?.toString() ?? '';
      String image = '';
      if (imageName.isNotEmpty) {
        image = imagePath.endsWith('/') ? '$imagePath$imageName' : imagePath;
      }
      return CategoryModel(id: id, name: name, image: image);
    }).toList();
  }

  Future<List<ProductModel>> fetchProductsByCategory(int categoryId) async {
  final url = Uri.parse('$base/Products/productList?category_id=$categoryId');
    final res = await http.get(url);
    if (res.statusCode != 200) return [];
    final jsonObj = json.decode(res.body) as Map<String, dynamic>;
    if (jsonObj['status'] != true) return [];
    final data = jsonObj['data'] as List<dynamic>? ?? [];
    return data.map((e) {
      final m = e as Map<String, dynamic>;
      final id = int.tryParse(m['product_id']?.toString() ?? '') ?? 0;
        final catId = int.tryParse(m['category_id']?.toString() ?? '') ?? 0;
      final name = m['name']?.toString() ?? '';
      final imagePath = m['image_path']?.toString() ?? '';
      final imageName = m['image_name']?.toString() ?? '';
      String image = '';
      if (imageName.isNotEmpty) {
        image = imagePath.endsWith('/') ? '$imagePath$imageName' : imagePath;
      }
      final mrp = (double.tryParse(m['mrp']?.toString() ?? '0') ?? 0).toInt();
      final price = (double.tryParse(m['price']?.toString() ?? '0') ?? 0).toInt();
      final discount = (double.tryParse(m['discount']?.toString() ?? '0') ?? 0).toInt();
      final rating = (double.tryParse(m['rating']?.toString() ?? '0') ?? 0.0);
      final unit = m['unit']?.toString() ?? '';
      final isFeatured = (m['is_featured']?.toString() ?? '').toLowerCase() == 'true';
      final isAvailable = (m['is_available']?.toString() ?? '').toLowerCase() == 'true';
      return ProductModel(
          id: id,
          name: name,
            categoryId: catId,
          mrp: mrp,
          price: price,
          discount: discount,
          rating: rating,
          unit: unit,
          image: image,
          isFeatured: isFeatured,
          isAvailable: isAvailable);
    }).toList();
  }

  /// Fetch cart items for a user. Returns a list of maps with keys used by UI:
  /// {id, title, price, quantity, image, stockQty}
  Future<List<Map<String, dynamic>>> fetchCart(int userId) async {
    final url = Uri.parse('$base/Cart/cartList?user_id=$userId');
    try {
      final res = await http.get(url).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final jsonObj = json.decode(res.body);
      if (jsonObj is! Map || jsonObj['status'] != true) return [];
      final data = jsonObj['data'] as List<dynamic>? ?? [];
      return data.map<Map<String, dynamic>>((e) {
        final m = e as Map<String, dynamic>;
        // Try several possible keys for title/name
        final title = m['name']?.toString() ?? m['title']?.toString() ?? m['product_name']?.toString() ?? '';
        final qty = int.tryParse(m['quantity']?.toString() ?? m['cart_qty']?.toString() ?? '0') ?? 0;
        final price = (double.tryParse(m['price']?.toString() ?? '0') ?? 0).toInt();
        final stockQty = int.tryParse(m['stock_quantity']?.toString() ?? m['stockQty']?.toString() ?? '0') ?? 0;
        final id = int.tryParse(m['cart_id']?.toString() ?? m['id']?.toString() ?? '') ?? DateTime.now().millisecondsSinceEpoch;
        final imagePath = m['image_path']?.toString() ?? '';
        final imageName = m['image_name']?.toString() ?? '';
        String image = '';
        if (imageName.isNotEmpty) {
          image = imagePath.endsWith('/') ? '$imagePath$imageName' : imagePath;
        } else if (imagePath.isNotEmpty && (imagePath.contains('.png') || imagePath.contains('.jpg') || imagePath.contains('.jpeg'))) {
          image = imagePath;
        }
        return {
          'id': id,
          'title': title,
          'price': price,
          'quantity': qty,
          'image': image,
          'stockQty': stockQty,
        };
      }).toList();
    } catch (e) {
      // ignore: avoid_print
      print('fetchCart error: $e');
      return [];
    }
  }

  /// Add item to cart for a user. Returns true if added successfully.
  /// Add item to cart for a user. Returns created cart_id on success, or null on failure.
  Future<int?> addToCart({required int userId, required int productId, required int quantity, required int price}) async {
    final url = Uri.parse('$base/Cart/addToCart');
    try {
      final body = {
        'user_id': userId.toString(),
        'product_id': productId.toString(),
        'quantity': quantity.toString(),
        'price': price.toString(),
      };
      final res = await http.post(url, body: body).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final jsonObj = json.decode(res.body);
      if (jsonObj is Map && (jsonObj['status'] == true || jsonObj['success'] == true)) {
        // Try to extract cart id from response (common keys: cart_id, id)
        final data = jsonObj['data'];
        if (data is Map) {
          final cid = int.tryParse(data['cart_id']?.toString() ?? data['id']?.toString() ?? '') ;
          if (cid != null) return cid;
        }
        // fallback: sometimes API returns id at root
        final rootId = int.tryParse(jsonObj['cart_id']?.toString() ?? jsonObj['id']?.toString() ?? '');
        if (rootId != null) return rootId;
        return DateTime.now().millisecondsSinceEpoch; // best-effort unique id
      }
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('addToCart error: $e');
      return null;
    }
  }

  /// Update cart item quantity/price using cart_id. Returns true on success.
  Future<bool> updateCart({required int cartId, required int quantity, required int price}) async {
    final url = Uri.parse('$base/Cart/updateCart');
    try {
      final body = {
        'cart_id': cartId.toString(),
        'quantity': quantity.toString(),
        'price': price.toString(),
      };
      final res = await http.post(url, body: body).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return false;
      final jsonObj = json.decode(res.body);
      if (jsonObj is Map && (jsonObj['status'] == true || jsonObj['success'] == true)) return true;
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('updateCart error: $e');
      return false;
    }
  }

  /// Helper to upload a single file field. Returns true if API returned success.
  Future<bool> _postMultipart(String path, Map<String, String> fields, {List<int>? imageBytes, String? filename, List<List<int>>? imagesBytes, List<String>? filenames, String imageField = 'image[]'}) async {
    try {
      final uri = Uri.parse('$base/$path');
      final req = http.MultipartRequest('POST', uri);
      req.fields.addAll(fields.map((k, v) => MapEntry(k, v)));
      if (imagesBytes != null && filenames != null && imagesBytes.isNotEmpty && filenames.isNotEmpty) {
        // multiple files (imagesBytes[i] with filenames[i])
        for (int i = 0; i < imagesBytes.length && i < filenames.length; i++) {
          final fname = filenames[i];
          String lower = fname.toLowerCase();
          String sub = 'jpeg';
          if (lower.endsWith('.png')) sub = 'png';
          else if (lower.endsWith('.jpg')) sub = 'jpeg';
          else if (lower.endsWith('.jpeg')) sub = 'jpeg';
          else if (lower.endsWith('.webp')) sub = 'webp';
          final multipartFile = http.MultipartFile.fromBytes(imageField, imagesBytes[i], filename: fname, contentType: MediaType('image', sub));
          req.files.add(multipartFile);
        }
      } else if (imageBytes != null && filename != null) {
        String lower = filename.toLowerCase();
        String sub = 'jpeg';
        if (lower.endsWith('.png')) sub = 'png';
        else if (lower.endsWith('.jpg')) sub = 'jpeg';
        else if (lower.endsWith('.jpeg')) sub = 'jpeg';
        else if (lower.endsWith('.webp')) sub = 'webp';
        final multipartFile = http.MultipartFile.fromBytes(imageField, imageBytes, filename: filename, contentType: MediaType('image', sub));
        req.files.add(multipartFile);
      }
      final streamed = await req.send().timeout(const Duration(seconds: 20));
      final res = await http.Response.fromStream(streamed);
      // log response for debugging
      // ignore: avoid_print
      print('POST $uri -> ${res.statusCode}');
      // ignore: avoid_print
      print('Response body: ${res.body}');
      if (res.statusCode != 200) return false;
      final jsonObj = json.decode(res.body);
      if (jsonObj is Map && (jsonObj['status'] == true || jsonObj['success'] == true)) return true;
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('_postMultipart error: $e');
      return false;
    }
  }

  /// Add banner via API: path expects 'Banners/addBanner' or similar.
  Future<bool> addBanner({required String title, String? description, List<int>? imageBytes, String? filename}) async {
    final fields = {'title': title, 'description': description ?? ''};
    return _postMultipart('Banners/addBanner', fields, imageBytes: imageBytes, filename: filename, imageField: 'image');
  }

  /// Update banner: expects banner_id, title, description, optional image
  Future<bool> updateBanner({required int bannerId, required String title, String? description, List<int>? imageBytes, String? filename}) async {
    final fields = {'banner_id': bannerId.toString(), 'title': title, 'description': description ?? ''};
    return _postMultipart('Banners/updateBanner', fields, imageBytes: imageBytes, filename: filename, imageField: 'image');
  }

  /// Delete banner by id (GET request with query param)
  Future<bool> deleteBanner({required int bannerId}) async {
    try {
      final url = Uri.parse('$base/Banners/deleteBanner?banner_id=$bannerId');
      final res = await http.get(url).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return false;
      final jsonObj = json.decode(res.body);
      if (jsonObj is Map && (jsonObj['status'] == true || jsonObj['success'] == true)) return true;
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('deleteBanner error: $e');
      return false;
    }
  }

  /// Add category via API: Categories/addCategory
  Future<bool> addCategory({required String title, String? description, List<int>? imageBytes, String? filename}) async {
    final fields = {'title': title, 'description': description ?? ''};
    return _postMultipart('Categories/addCategory', fields, imageBytes: imageBytes, filename: filename, imageField: 'image');
  }

  /// Update category
  Future<bool> updateCategory({required int categoryId, required String title, String? description, List<int>? imageBytes, String? filename}) async {
    final fields = {'category_id': categoryId.toString(), 'title': title, 'description': description ?? ''};
    return _postMultipart('Categories/updateCategory', fields, imageBytes: imageBytes, filename: filename, imageField: 'image');
  }

  Future<bool> deleteCategory({required int categoryId}) async {
    try {
      final url = Uri.parse('$base/Categories/deleteCategory?category_id=$categoryId');
      final res = await http.get(url).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return false;
      final jsonObj = json.decode(res.body);
      if (jsonObj is Map && (jsonObj['status'] == true || jsonObj['success'] == true)) return true;
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('deleteCategory error: $e');
      return false;
    }
  }

  /// Add product via API: Products/addProduct. Accepts many fields as strings.
  Future<bool> addProduct({required int categoryId, required String name, String? mrp, String? price, String? discount, String? unit, List<int>? imageBytes, String? filename, List<List<int>>? imagesBytes, List<String>? filenames, Map<String, String>? extra}) async {
    final fields = <String, String>{
      'category_id': categoryId.toString(),
      'name': name,
      if (mrp != null) 'mrp': mrp,
      if (price != null) 'price': price,
      if (discount != null) 'discount': discount,
      if (unit != null) 'unit': unit,
    };
    if (extra != null) fields.addAll(extra);
    return _postMultipart('Products/addProduct', fields, imageBytes: imageBytes, filename: filename, imagesBytes: imagesBytes, filenames: filenames, imageField: 'images[]');
  }

  /// Update product (multipart, include product_id)
  Future<bool> updateProduct({required int productId, required int categoryId, required String name, String? mrp, String? price, String? discount, String? unit, List<List<int>>? imagesBytes, List<String>? filenames, Map<String, String>? extra}) async {
    final fields = <String, String>{
      'product_id': productId.toString(),
      'category_id': categoryId.toString(),
      'name': name,
      if (mrp != null) 'mrp': mrp,
      if (price != null) 'price': price,
      if (discount != null) 'discount': discount,
      if (unit != null) 'unit': unit,
    };
    if (extra != null) fields.addAll(extra);
    return _postMultipart('Products/updateProduct', fields, imagesBytes: imagesBytes, filenames: filenames, imageField: 'images[]');
  }

  Future<bool> deleteProduct({required int productId}) async {
    try {
      final url = Uri.parse('$base/Products/deleteProduct?product_id=$productId');
      final res = await http.get(url).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return false;
      final jsonObj = json.decode(res.body);
      if (jsonObj is Map && (jsonObj['status'] == true || jsonObj['success'] == true)) return true;
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('deleteProduct error: $e');
      return false;
    }
  }
}

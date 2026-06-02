import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

Widget widgetForImagePath(
  String? path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.contain,
}) {
  // Show a placeholder when there is no usable image URL
  if (path == null || path.isEmpty) {
    return const Icon(
      Icons.image_not_supported,
      color: Colors.grey,
    );
  }

  // Load via network; the errorBuilder shows a broken image icon on failure.
  // On web, using Image.network avoids browser fetch restrictions that cause
  // http.get to fail with 'ClientException: Failed to fetch'. Use Image.network
  // for web and http.get + Image.memory for native platforms.
  if (kIsWeb) {
    // Only allow network/data URLs on web. Prevent passing local file paths
    // (file://, absolute OS paths) to Image.network which may lead to
    // unsupported Image.file usage or browser errors.
    final uri = Uri.tryParse(path);
    if (uri == null) {
      return const Icon(Icons.broken_image, color: Colors.grey);
    }

    final scheme = uri.scheme.toLowerCase();
    if (scheme == 'http' || scheme == 'https' || scheme == 'data') {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          // ignore: avoid_print
          print('Image.network error for: $path — $error');
          return const Icon(Icons.broken_image, color: Colors.grey);
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          );
        },
      );
    }

    // Unsupported scheme for web (for example: file:// or bare filesystem path).
    // Show a broken image icon instead of attempting platform-specific rendering.
    return const Icon(Icons.broken_image, color: Colors.grey);
  }

  // Native platforms: fetch bytes and render Image.memory
  return FutureBuilder<http.Response>(
    future: http.get(Uri.parse(path)).timeout(const Duration(seconds: 8)),
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(
          child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }

      if (snapshot.hasError || snapshot.data == null) {
        // ignore: avoid_print
        print('Image fetch error for: $path — ${snapshot.error}');
        return const Icon(Icons.broken_image, color: Colors.grey);
      }

      final res = snapshot.data!;
      if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
        final bytes = res.bodyBytes;
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
        );
      }

      // fallback
      // ignore: avoid_print
      print('Image load failed (status ${res.statusCode}) for: $path');
      return const Icon(Icons.broken_image, color: Colors.grey);
    },
  );
}

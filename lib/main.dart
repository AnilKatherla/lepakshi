import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'src/cart_model.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/category_screen.dart';
import 'screens/product_list_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/order_tracking_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/add_address_screen.dart';
import 'screens/main_tabs.dart';
import 'screens/update_banner_screen.dart';
import 'screens/update_category_screen.dart';
import 'screens/update_product_screen.dart';

import 'screens/profile_page.dart';

void main() {
  runApp(const JobAppUpdated());
}

class JobAppUpdated extends StatelessWidget {
  const JobAppUpdated({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CartModel(),
      child: MaterialApp(
        title: 'Lepakshi Admin',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          useMaterial3: false,
        ),
        debugShowCheckedModeBanner: false,

        // Start with login for admin
        initialRoute: '/login',

        routes: {
          '/splash': (context) => SplashScreen(),

          '/login': (context) => const LoginScreen(),
          '/main': (context) => MainTabsScreen(),
          '/register': (context) => RegisterScreen(),
          '/home': (context) => HomeScreen(),
          '/category': (context) => CategoryScreen(category: 'All'),
          // product_list reads arguments for category
          '/product_detail': (context) => ProductDetailScreen(),
          '/product_list': (context) => ProductListScreen(),
          '/cart': (context) => CartScreen(),
          '/checkout': (context) => CheckoutScreen(),
          '/order_tracking': (context) => OrderTrackingScreen(),
          '/add_address': (context) => AddAddressScreen(),
          // Profile route
          '/profile': (context) => ProfilePage(),
          '/update_banner': (context) => UpdateBannerScreen(),
          '/update_category': (context) => UpdateCategoryScreen(),
          '/update_product': (context) => UpdateProductScreen(),
        },
      ),
    );
  }
}

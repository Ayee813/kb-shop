import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

// import your pages
import 'pages/dashboard_page.dart';
import 'pages/products_page.dart';
import 'pages/customers_order_page.dart';
import 'pages/materail_order_page.dart';

// import your theme style
import 'theme/bottom_navigation_bar_style.dart';
import 'app_color.dart'; // Make sure to import your app colors

//app header
import 'header.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  final List<String> _titles = const [
    "Dashboard",
    "Products",
    "Customer Orders",
    "Material Orders",
  ];

  final List<Widget> _pages = const [
    DashboardPage(),
    ProductsPage(),
    CustomersOrderPage(),
    MaterailOrderPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor, // Add this line
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56.0),
        child: AppHeader(title: _titles[_currentIndex]),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.backgroundColor, // Ensure full coverage
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: FBottomNavigationBar(
        style: FTheme.of(context).bottomNavigationBarStyle,
        index: _currentIndex,
        onChange: (index) {
          setState(() => _currentIndex = index);
        },
        children: const [
          FBottomNavigationBarItem(
            icon: Icon(FIcons.house),
            label: Text("Dashboard"),
            autofocus: false,
            focusNode: null,
          ),
          FBottomNavigationBarItem(
            icon: Icon(FIcons.box),
            label: Text("Products"),
            autofocus: false,
            focusNode: null,
          ),
          FBottomNavigationBarItem(
            icon: Icon(FIcons.users),
            label: Text("Orders"),
            autofocus: false,
            focusNode: null,
          ),
          FBottomNavigationBarItem(
            icon: Icon(FIcons.layers),
            label: Text("Materials"),
            autofocus: false,
            focusNode: null,
          ),
        ],
      ),
    );
  }
}
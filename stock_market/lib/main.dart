/// main.dart
///
/// Entry point for the Stock Market Dashboard application.
/// The root StatefulWidget (MainScreen) creates ALL controllers once
/// and disposes them once — ensuring a single source of truth.
///
/// DEPENDENCY INJECTION via constructor is used here instead of
/// InheritedWidget or Provider to keep the project dependency-free.
/// In production, use provider or riverpod packages.
/// The key principle: controllers are created ONCE in the root widget
/// (main StatefulWidget) and disposed ONCE in its dispose() method.
/// Never create controllers inside build() — it runs on every rebuild.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/constants/app_constants.dart';
import 'domain/controllers/alert_stream_controller.dart';
import 'domain/controllers/portfolio_controller.dart';
import 'domain/controllers/stock_stream_controller.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/portfolio_screen.dart';
import 'presentation/screens/watchlist_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppConstants.darkBackground,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const StockMarketApp());
}

class StockMarketApp extends StatelessWidget {
  const StockMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stock Market Live',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppConstants.darkBackground,
        colorScheme: const ColorScheme.dark(
          surface: AppConstants.darkBackground,
          primary: AppConstants.accentBlue,
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainScreen(),
    );
  }
}

/// Root widget that owns ALL controller lifecycles.
/// Controllers are created in initState() and disposed in dispose().
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final StockStreamController _stockController;
  late final AlertStreamController _alertController;
  late final PortfolioController _portfolioController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();

    // 1. Stock feed — the primary data source
    _stockController = StockStreamController();
    _stockController.startFeed();

    // 2. Alert stream — chained from stocks stream
    _alertController = AlertStreamController();
    _alertController.initialize(_stockController.stocksStream);

    // 3. Portfolio — chained from stocks stream
    _portfolioController = PortfolioController();
    _portfolioController.initialize(_stockController.stocksStream);
  }

  @override
  void dispose() {
    // Dispose in reverse dependency order:
    // downstream consumers first, then the source.
    _portfolioController.dispose();
    _alertController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentTabIndex,
        children: [
          DashboardScreen(
            stockController: _stockController,
            alertController: _alertController,
          ),
          WatchlistScreen(stockController: _stockController),
          PortfolioScreen(portfolioController: _portfolioController),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppConstants.cardBackground,
        border: Border(
          top: BorderSide(
            color: AppConstants.surfaceColor.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentTabIndex,
        onTap: (index) => setState(() => _currentTabIndex = index),
        backgroundColor: AppConstants.cardBackground,
        selectedItemColor: AppConstants.accentBlue,
        unselectedItemColor: AppConstants.textSecondary,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'Market',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star_outline),
            label: 'Watchlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Portfolio',
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'providers/vault_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/vault_screen.dart';
import 'screens/milestones_screen.dart';
import 'screens/handover_screen.dart';
import 'dart:ui';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VaultProvider()),
      ],
      child: const PaperTrailApp(),
    ),
  );
}

class PaperTrailApp extends StatelessWidget {
  const PaperTrailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Paper Trail',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainScaffold(),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const VaultScreen(),
    const MilestonesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: Text(
          _currentIndex == 0 ? 'THE PAPER TRAIL' : (_currentIndex == 1 ? 'THE VAULT' : 'MILESTONES'),
          style: const TextStyle(letterSpacing: 2, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        actions: [
          if (_currentIndex == 1) // Only show in Vault for now
            IconButton(
              icon: const Icon(Icons.handshake_rounded, color: AppColors.accent),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HandoverScreen()),
              ),
            ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                height: 64, // Slightly smaller to avoid overflow
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(13),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: AppColors.glassBorder, width: 0.5),
                ),
                child: BottomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: (index) => setState(() => _currentIndex = index),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  selectedItemColor: AppColors.accent,
                  unselectedItemColor: AppColors.textSecondary,
                  showSelectedLabels: false,
                  showUnselectedLabels: false,
                  type: BottomNavigationBarType.fixed,
                  items: const [
                    BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
                    BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Vault'),
                    BottomNavigationBarItem(icon: Icon(Icons.emoji_events_rounded), label: 'Milestones'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

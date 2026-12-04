import 'package:flutter/material.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/pets/screens/pets_screen.dart';
import '../../features/care_tasks/screens/care_tasks_screen.dart';
import '../../features/health/screens/health_records_screen.dart';
import '../../features/ai/screens/ai_screen.dart';
import '../theme/app_theme.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  void _onNavigate(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ✅ نقلنا القائمة هنا عشان نقدر نوصل لدالة _onNavigate
    final List<Widget> screens = [
      HomeScreen(onNavigate: (index) => _onNavigate(index)),
      const PetsScreen(),
      const CareTasksScreen(),
      const HealthRecordsScreen(),
      const AiScreen(),
    ];

    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      body: isDesktop
          ? Row(
              children: [
                NavigationRail(
                  extended: true,
                  backgroundColor: Colors.white,
                  selectedIndex: _currentIndex,
                  onDestinationSelected: _onNavigate,
                  labelType: NavigationRailLabelType.none,
                  selectedIconTheme:
                      const IconThemeData(color: AppTheme.primaryColor),
                  selectedLabelTextStyle: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo'),
                  destinations: const [
                    NavigationRailDestination(
                        icon: Icon(Icons.dashboard_outlined),
                        selectedIcon: Icon(Icons.dashboard),
                        label: Text('الرئيسية')),
                    NavigationRailDestination(
                        icon: Icon(Icons.pets_outlined),
                        selectedIcon: Icon(Icons.pets),
                        label: Text('حيواناتي')),
                    NavigationRailDestination(
                        icon: Icon(Icons.checklist_outlined),
                        selectedIcon: Icon(Icons.checklist),
                        label: Text('المهام')),
                    NavigationRailDestination(
                        icon: Icon(Icons.medical_services_outlined),
                        selectedIcon: Icon(Icons.medical_services),
                        label: Text('السجل الصحي')),
                    NavigationRailDestination(
                        icon: Icon(Icons.auto_awesome_outlined),
                        selectedIcon: Icon(Icons.auto_awesome),
                        label: Text('الذكاء الاصطناعي')),
                  ],
                ),
                const VerticalDivider(
                    thickness: 1, width: 1, color: Color(0xFFE2E8F0)),
                Expanded(child: screens[_currentIndex]),
              ],
            )
          : Scaffold(
              body: screens[_currentIndex],
              bottomNavigationBar: NavigationBar(
                selectedIndex: _currentIndex,
                onDestinationSelected: _onNavigate,
                backgroundColor: Colors.white,
                indicatorColor: AppTheme.primaryColor.withOpacity(0.1),
                destinations: const [
                  NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon:
                          Icon(Icons.dashboard, color: AppTheme.primaryColor),
                      label: 'الرئيسية'),
                  NavigationDestination(
                      icon: Icon(Icons.pets_outlined),
                      selectedIcon:
                          Icon(Icons.pets, color: AppTheme.primaryColor),
                      label: 'حيواناتي'),
                  NavigationDestination(
                      icon: Icon(Icons.checklist_outlined),
                      selectedIcon:
                          Icon(Icons.checklist, color: AppTheme.primaryColor),
                      label: 'المهام'),
                  NavigationDestination(
                      icon: Icon(Icons.medical_services_outlined),
                      selectedIcon: Icon(Icons.medical_services,
                          color: AppTheme.primaryColor),
                      label: 'السجل'),
                  NavigationDestination(
                      icon: Icon(Icons.auto_awesome_outlined),
                      selectedIcon: Icon(Icons.auto_awesome,
                          color: AppTheme.primaryColor),
                      label: 'AI'),
                ],
              ),
            ),
    );
  }
}

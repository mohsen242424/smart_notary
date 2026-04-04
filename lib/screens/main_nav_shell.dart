import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';
import 'account_page.dart';
import 'appointments_page.dart';
import 'certificate_page.dart';
import 'home_page.dart';
import 'tips_page.dart';

class MainNavShell extends StatefulWidget {
  const MainNavShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainNavShell> createState() => _MainNavShellState();
}

class _MainNavShellState extends State<MainNavShell> {
  late int _currentIndex;

  static const _pages = <Widget>[
    HomePage(),
    AppointmentsPage(),
    CertificatePage(),
    TipsPage(),
    AccountPage(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _pages.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Color(0xFFECEFF4), width: 1),
            ),
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (i) => setState(() => _currentIndex = i),
            backgroundColor: Colors.white,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            indicatorColor: kPrimaryBlue.withValues(alpha: 0.15),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded, color: kPrimaryBlue),
                label: 'الرئيسية',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month_rounded, color: kPrimaryBlue),
                label: 'المواعيد',
              ),
              NavigationDestination(
                icon: Icon(Icons.verified_outlined),
                selectedIcon: Icon(Icons.verified_rounded, color: kPrimaryBlue),
                label: 'الشهادة',
              ),
              NavigationDestination(
                icon: Icon(Icons.tips_and_updates_outlined),
                selectedIcon: Icon(Icons.tips_and_updates_rounded, color: kPrimaryBlue),
                label: 'نصائح',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person_rounded, color: kPrimaryBlue),
                label: 'الحساب',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: NavigationBar(
                height: 65,
                selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          indicatorColor: kPrimaryBlue.withValues(alpha: 0.15),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded, color: kPrimaryBlue),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month_rounded, color: kPrimaryBlue),
              label: l10n.navAppointments,
            ),
            NavigationDestination(
              icon: const Icon(Icons.verified_outlined),
              selectedIcon: const Icon(Icons.verified_rounded, color: kPrimaryBlue),
              label: l10n.navCertificate,
            ),
            NavigationDestination(
              icon: const Icon(Icons.tips_and_updates_outlined),
              selectedIcon: const Icon(Icons.tips_and_updates_rounded, color: kPrimaryBlue),
              label: l10n.navTips,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person_rounded, color: kPrimaryBlue),
              label: l10n.navAccount,
            ),
          ],
        ),
      ),
    ),
  ),
      ),
    );
  }
}

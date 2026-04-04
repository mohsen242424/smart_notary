import 'package:flutter/material.dart';

import '../../theme/brand_colors.dart';
import 'health_centers_page.dart';
import 'manaa_start_backdrop.dart';
import 'start_help_page.dart';
import 'start_home_body.dart';

/// شاشة البداية مع شريط تنقّل سفلي: مساعدة | الدخول | المراكز الصحية.
class StartShellScreen extends StatefulWidget {
  const StartShellScreen({super.key});

  @override
  State<StartShellScreen> createState() => _StartShellScreenState();
}

class _StartShellScreenState extends State<StartShellScreen> {
  int _index = 1;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [
            StartHelpPage(),
            _EntryTab(),
            HealthCentersPage(),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Color(0xFFECEFF4), width: 1),
            ),
          ),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            backgroundColor: Colors.white,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            indicatorColor: kPrimaryBlue.withValues(alpha: 0.15),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.help_outline_rounded),
                selectedIcon: Icon(Icons.help_rounded, color: kPrimaryBlue),
                label: 'المساعدة',
              ),
              NavigationDestination(
                icon: Icon(Icons.home_work_outlined),
                selectedIcon: Icon(Icons.home_work_rounded, color: kPrimaryBlue),
                label: 'الدخول',
              ),
              NavigationDestination(
                icon: Icon(Icons.health_and_safety_outlined),
                selectedIcon:
                    Icon(Icons.health_and_safety_rounded, color: kPrimaryBlue),
                label: 'المراكز الصحية',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryTab extends StatelessWidget {
  const _EntryTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: ManaaStartBackdrop(
        child: SafeArea(
          child: const StartHomeBody(),
        ),
      ),
    );
  }
}

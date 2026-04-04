import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/auth_service.dart';
import '../theme/brand_colors.dart';
import 'child_detail_page.dart';
import 'main_nav_shell.dart';

class _HomePreparedData {
  const _HomePreparedData({
    required this.userName,
    required this.childRefs,
    required this.heroChildRef,
  });

  final String userName;
  final List<DocumentReference<Map<String, dynamic>>> childRefs;
  final DocumentReference<Map<String, dynamic>> heroChildRef;
}

Future<_HomePreparedData?> _prepareHomeData() async {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) return null;

  final uid = currentUser.uid;

  // Profile for display name only
  final profile = await AuthService().getCurrentUserProfile();
  final displayName = (profile?['display_name'] as String?)?.trim();
  final name        = (profile?['name']         as String?)?.trim();
  final userName    = (displayName?.isNotEmpty == true)
      ? displayName!
      : (name?.isNotEmpty == true ? name! : 'المستخدم');

  // Fetch children linked to this parent
  final childrenSnap = await FirebaseFirestore.instance
      .collection('child')
      .where('parent_uid', isEqualTo: uid)
      .get();

  final childRefs = childrenSnap.docs
      .map((doc) => doc.reference)
      .toList();

  // Hero child for the reminder card: first child or a placeholder
  final heroChildRef = childRefs.isNotEmpty
      ? childRefs.first
      : FirebaseFirestore.instance.collection('child').doc(uid);

  return _HomePreparedData(
    userName:     userName,
    childRefs:    childRefs,
    heroChildRef: heroChildRef,
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<_HomePreparedData?> _homeFuture;

  @override
  void initState() {
    super.initState();
    _homeFuture = _prepareHomeData();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HomePreparedData?>(
      future: _homeFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: kPrimaryBackground,
            body: const SafeArea(
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return Scaffold(
            backgroundColor: kPrimaryBackground,
            body: const SafeArea(
              child: Center(child: Text('تعذر تحميل الملف الشخصي')),
            ),
          );
        }

        return Scaffold(
          backgroundColor: kPrimaryBackground,
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _TopHeroSection(
                  userName: data.userName,
                  childRef: data.heroChildRef,
                  fallbackChildName: data.userName,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _SectionTitle('أطفال العائلة'),
                      const SizedBox(height: 8),
                      _ChildrenCardsSection(childRefs: data.childRefs),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TopHeroSection extends StatelessWidget {
  const _TopHeroSection({
    required this.userName,
    required this.childRef,
    required this.fallbackChildName,
  });

  final String userName;
  final DocumentReference<Map<String, dynamic>> childRef;
  final String fallbackChildName;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isSmall = width < 380;
    final isLarge = width >= 500;

    final heroNameSize = isSmall ? 34.0 : (isLarge ? 50.0 : 44.0);
    final quickCardHeight = isSmall ? 145.0 : (isLarge ? 185.0 : 165.0);
    final quickCardIconSize = isSmall ? 30.0 : (isLarge ? 42.0 : 38.0);
    final quickCardFontSize = isSmall ? 14.5 : (isLarge ? 19.0 : 17.0);
    final cardsGap = isSmall ? 8.0 : 12.0;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E86DE), Color(0xFF35C38F)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'مرحباً',
                      style: TextStyle(color: Color(0xDFFFFFFF), fontSize: 20),
                    ),
                    Text(
                      userName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: heroNameSize,
                        height: 0.95,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _ReminderCard(
            childRef: childRef,
            fallbackChildName: fallbackChildName,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  titleAr: 'نصائح صحية',
                  icon: Icons.lightbulb_outline_rounded,
                  iconColor: const Color(0xFFF39C12),
                  cardColor: const Color(0xFFF4EEE6),
                  cardHeight: quickCardHeight,
                  iconSize: quickCardIconSize,
                  titleSize: quickCardFontSize,
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const MainNavShell(initialIndex: 3),
                      ),
                      (_) => false,
                    );
                  },
                ),
              ),
              SizedBox(width: cardsGap),
              Expanded(
                child: _QuickActionCard(
                  titleAr: 'شهادة التطعيم',
                  icon: Icons.workspace_premium_outlined,
                  iconColor: const Color(0xFF43B581),
                  cardColor: const Color(0xFFEAF4F1),
                  cardHeight: quickCardHeight,
                  iconSize: quickCardIconSize,
                  titleSize: quickCardFontSize,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChildDetailPage(
                          childRef: childRef,
                          fallbackChildName: fallbackChildName,
                          fallbackNationalId: 'غير متوفر',
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: cardsGap),
              Expanded(
                child: _QuickActionCard(
                  titleAr: 'حجز موعد',
                  icon: Icons.calendar_month_outlined,
                  iconColor: const Color(0xFF2D7DD2),
                  cardColor: const Color(0xFFEAF0FA),
                  cardHeight: quickCardHeight,
                  iconSize: quickCardIconSize,
                  titleSize: quickCardFontSize,
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const MainNavShell(initialIndex: 1),
                      ),
                      (_) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.childRef,
    required this.fallbackChildName,
  });

  final DocumentReference<Map<String, dynamic>> childRef;
  final String fallbackChildName;

  @override
  Widget build(BuildContext context) {
    final stream = FirebaseFirestore.instance
        .collection('appointments')
        .where('child_id', isEqualTo: childRef)
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final now = DateTime.now();

        DateTime? bestDate;
        for (final d in docs) {
          final data = d.data();
          final status =
              (data['appointment_status'] as String?)?.toLowerCase() ?? '';
          if (status == 'cancelled' || status == 'completed') continue;
          final ts = data['planned_date'] as Timestamp?;
          final date = ts?.toDate();
          if (date == null) continue;
          if (bestDate == null || date.isBefore(bestDate)) {
            bestDate = date;
          }
        }

        var message = 'لا يوجد موعد تطعيم قادم';
        if (bestDate != null) {
          final rawDays = bestDate.difference(now).inHours / 24;
          final days = rawDays.ceil();
          final name = fallbackChildName;
          if (days > 0) {
            final dayWord = _arabicDayWord(days);
            final daysText = days == 1 ? 'يوم واحد' : '$days $dayWord';
            message = 'تبقى $daysText على موعد تطعيم $name';
          } else if (days == 0) {
            message = 'موعد تطعيم $name اليوم';
          } else {
            final lateDays = days.abs();
            final dayWord = _arabicDayWord(lateDays);
            final lateText = lateDays == 1 ? 'يوم واحد' : '$lateDays $dayWord';
            message = 'موعد تطعيم $name متأخر $lateText';
          }
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFF9E2C),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.titleAr,
    required this.icon,
    required this.iconColor,
    required this.cardColor,
    required this.cardHeight,
    required this.iconSize,
    required this.titleSize,
    required this.onTap,
  });

  final String titleAr;
  final IconData icon;
  final Color iconColor;
  final Color cardColor;
  final double cardHeight;
  final double iconSize;
  final double titleSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: onTap,
      child: Container(
        height: cardHeight,
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icon, color: iconColor, size: iconSize),
            const Spacer(),
            Text(
              titleAr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kPrimaryText,
                fontSize: titleSize,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final fontSize = width < 380 ? 14.5 : (width >= 500 ? 18.0 : 16.0);
    return Text(
      text,
      style: TextStyle(
        color: kPrimaryText,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _ChildrenCardsSection extends StatelessWidget {
  const _ChildrenCardsSection({required this.childRefs});

  final List<DocumentReference<Map<String, dynamic>>> childRefs;

  @override
  Widget build(BuildContext context) {
    if (childRefs.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(color: Color(0x0C000000), blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Icon(
              Icons.child_care_outlined,
              color: kSecondaryText.withValues(alpha: 0.4),
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'لا يوجد أطفال مرتبطون بهذا الحساب',
              style: TextStyle(color: kSecondaryText, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < childRefs.length; i++) ...[
          _ChildInfoCard(
            childRef: childRefs[i],
            fallbackChildName: 'طفل',
            fallbackNationalId: 'غير متوفر',
          ),
          if (i != childRefs.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ChildInfoCard extends StatelessWidget {
  const _ChildInfoCard({
    required this.childRef,
    required this.fallbackChildName,
    required this.fallbackNationalId,
  });

  final DocumentReference<Map<String, dynamic>> childRef;
  final String fallbackChildName;
  final String fallbackNationalId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: childRef.snapshots(),
      builder: (context, childSnapshot) {
        final childData = childSnapshot.data?.data() ?? <String, dynamic>{};
        final childName = _readText(childData, const [
          'child_name',
          'name',
          'display_name',
        ], fallbackChildName);
        final nationalId = _readText(childData, const [
          'child_national_id',
          'national_id',
          'id_number',
        ], fallbackNationalId);
        final birthDate = _readDate(childData);
        final ageLabel = _ageLabel(birthDate);

        return FutureBuilder<_NextAppointmentData>(
          future: _fetchNextAppointment(childRef),
          builder: (context, apptSnapshot) {
            final next =
                apptSnapshot.data ?? const _NextAppointmentData.empty();
            final cardStatusColor = next.isOverdue
                ? kError
                : next.hasAppointment
                ? kPrimaryBlue
                : kSecondaryText;

            return LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final isSmall = w < 360;
                final radius = isSmall ? 20.0 : 24.0;

                return InkWell(
                  borderRadius: BorderRadius.circular(radius),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChildDetailPage(
                          childRef: childRef,
                          fallbackChildName: childName,
                          fallbackNationalId: nationalId,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(radius),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 16,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Status accent strip (leading/start side — right in Arabic RTL)
                          Container(
                            width: 5,
                            decoration: BoxDecoration(
                              color: cardStatusColor,
                              borderRadius: BorderRadiusDirectional.only(
                                topStart: Radius.circular(radius),
                                bottomStart: Radius.circular(radius),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(isSmall ? 12 : 14),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      // Status badge (trailing/left side)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cardStatusColor.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          next.isOverdue
                                              ? 'متأخر'
                                              : next.hasAppointment
                                              ? 'قادم'
                                              : 'لا يوجد',
                                          style: TextStyle(
                                            color: cardStatusColor,
                                            fontSize: isSmall ? 11 : 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      // Name & age (right-aligned in Arabic)
                                      Flexible(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              childName,
                                              style: TextStyle(
                                                color: kPrimaryText,
                                                fontSize: isSmall ? 18 : 22,
                                                fontWeight: FontWeight.w800,
                                              ),
                                              textAlign: TextAlign.end,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              ageLabel,
                                              style: TextStyle(
                                                color: kSecondaryText,
                                                fontSize: isSmall ? 12 : 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: isSmall ? 10 : 12),
                                      // Gradient avatar with child's initial
                                      Container(
                                        width: isSmall ? 50 : 58,
                                        height: isSmall ? 50 : 58,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFF2E86DE),
                                              Color(0xFF35C38F),
                                            ],
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            childName.isNotEmpty ? childName[0] : '؟',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: isSmall ? 20 : 24,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  // Appointment info box
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isSmall ? 10 : 12,
                                      vertical: isSmall ? 9 : 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: next.isOverdue
                                          ? kError.withValues(alpha: 0.07)
                                          : const Color(0xFFEAF2FB),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          next.dateLabel,
                                          style: TextStyle(
                                            color: cardStatusColor,
                                            fontSize: isSmall ? 12 : 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                next.hasAppointment
                                                    ? 'التطعيم القادم'
                                                    : 'لا يوجد موعد قادم',
                                                style: TextStyle(
                                                  color: kSecondaryText,
                                                  fontSize: isSmall ? 11 : 12,
                                                ),
                                              ),
                                              if (next.hasAppointment) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  next.vaccineName,
                                                  style: TextStyle(
                                                    color: kPrimaryText,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: isSmall ? 13 : 15,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  textAlign: TextAlign.end,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          Icons.vaccines_outlined,
                                          color: cardStatusColor,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<_NextAppointmentData> _fetchNextAppointment(
    DocumentReference<Map<String, dynamic>> childReference,
  ) async {
    final query = await FirebaseFirestore.instance
        .collection('appointments')
        .where('child_id', isEqualTo: childReference)
        .get();

    final now = DateTime.now();
    DateTime? bestDate;
    Map<String, dynamic>? bestData;

    for (final doc in query.docs) {
      final data = doc.data();
      final status =
          (data['appointment_status'] as String?)?.toLowerCase() ?? '';
      if (status == 'cancelled' || status == 'completed') continue;
      final planned = data['planned_date'] as Timestamp?;
      final date = planned?.toDate();
      if (date == null) continue;
      if (bestDate == null || date.isBefore(bestDate)) {
        bestDate = date;
        bestData = data;
      }
    }

    if (bestDate == null || bestData == null) {
      return const _NextAppointmentData.empty();
    }

    final vaccineField = bestData['vaccine_id'];
    String vaccineName = 'مطعوم';
    if (vaccineField is DocumentReference<Map<String, dynamic>>) {
      final vaccineDoc = await vaccineField.get();
      final vaccineData = vaccineDoc.data();
      final fromDb = (vaccineData?['vaccine_name'] as String?)?.trim();
      if (fromDb != null && fromDb.isNotEmpty) vaccineName = fromDb;
    } else if (vaccineField is DocumentReference) {
      final vaccineDoc = await FirebaseFirestore.instance
          .doc(vaccineField.path)
          .get();
      final vaccineData = vaccineDoc.data();
      final fromDb = (vaccineData?['vaccine_name'] as String?)?.trim();
      if (fromDb != null && fromDb.isNotEmpty) vaccineName = fromDb;
    } else if (vaccineField is String && vaccineField.isNotEmpty) {
      final vaccineDoc = await FirebaseFirestore.instance
          .collection('vaccines_master')
          .doc(vaccineField)
          .get();
      final vaccineData = vaccineDoc.data();
      final fromDb = (vaccineData?['vaccine_name'] as String?)?.trim();
      if (fromDb != null && fromDb.isNotEmpty) vaccineName = fromDb;
    }

    return _NextAppointmentData(
      hasAppointment: true,
      isOverdue: bestDate.isBefore(now),
      dateLabel: _formatDate(bestDate),
      vaccineName: vaccineName,
    );
  }

  static String _formatDate(DateTime date) {
    const months = <int, String>{
      1: 'يناير',
      2: 'فبراير',
      3: 'مارس',
      4: 'أبريل',
      5: 'مايو',
      6: 'يونيو',
      7: 'يوليو',
      8: 'أغسطس',
      9: 'سبتمبر',
      10: 'أكتوبر',
      11: 'نوفمبر',
      12: 'ديسمبر',
    };
    return '${date.day} ${months[date.month] ?? ''}';
  }

  static String _readText(
    Map<String, dynamic> data,
    List<String> keys,
    String fallback,
  ) {
    for (final key in keys) {
      final value = (data[key] as String?)?.trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return fallback;
  }

  static DateTime? _readDate(Map<String, dynamic> data) {
    final dynamicCandidates = [
      data['birth_date'],
      data['date_of_birth'],
      data['dob'],
    ];
    for (final raw in dynamicCandidates) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is DateTime) return raw;
      if (raw is String && raw.trim().isNotEmpty) {
        final parsed = DateTime.tryParse(raw.trim());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static String _ageLabel(DateTime? birthDate) {
    if (birthDate == null) return 'العمر غير متوفر';
    final now = DateTime.now();
    var years = now.year - birthDate.year;
    var months = now.month - birthDate.month;
    if (now.day < birthDate.day) months -= 1;
    if (months < 0) {
      years -= 1;
      months += 12;
    }
    if (years <= 0) {
      if (months == 1) return 'شهر واحد';
      return '$months ${_arabicMonthWord(months)}';
    }
    if (months == 0) {
      if (years == 1) return 'سنة واحدة';
      return '$years ${_arabicYearWord(years)}';
    }
    final yearText = years == 1
        ? 'سنة واحدة'
        : '$years ${_arabicYearWord(years)}';
    final monthText = months == 1
        ? 'شهر واحد'
        : '$months ${_arabicMonthWord(months)}';
    return '$yearText و $monthText';
  }

  static String _arabicYearWord(int n) {
    if (n == 1) return 'سنة';
    if (n == 2) return 'سنتين';
    if (n >= 3 && n <= 10) return 'سنوات';
    return 'سنة';
  }

  static String _arabicMonthWord(int n) {
    if (n == 1) return 'شهر';
    if (n == 2) return 'شهرين';
    if (n >= 3 && n <= 10) return 'أشهر';
    return 'شهراً';
  }
}

class _NextAppointmentData {
  const _NextAppointmentData({
    required this.hasAppointment,
    required this.isOverdue,
    required this.dateLabel,
    required this.vaccineName,
  });

  const _NextAppointmentData.empty()
    : hasAppointment = false,
      isOverdue = false,
      dateLabel = 'لا يوجد',
      vaccineName = '—';

  final bool hasAppointment;
  final bool isOverdue;
  final String dateLabel;
  final String vaccineName;
}

String _arabicDayWord(int n) {
  if (n == 1) return 'يوم';
  if (n == 2) return 'يومين';
  if (n >= 3 && n <= 10) return 'أيام';
  return 'يوماً';
}

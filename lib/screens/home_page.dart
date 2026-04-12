import 'dart:async';
import 'dart:math' show min;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_service.dart';
import '../models/appointment.dart';
import '../providers/selected_child_provider.dart';
import '../l10n/app_localizations.dart';
import '../l10n/bilingual_fields.dart';
import '../l10n/format_helpers.dart';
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

Future<_HomePreparedData?> _prepareHomeData(Locale locale) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) return null;

  final uid = currentUser.uid;

  // Profile for display name only
  final profile = await AuthService().getCurrentUserProfile();
  final userName = localizedUserDisplayName(locale, profile ?? {}, '');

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
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return FutureBuilder<_HomePreparedData?>(
      key: ValueKey<String>(locale.languageCode),
      future: _prepareHomeData(locale),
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
            body: SafeArea(
              child: Center(
                child: Text(AppLocalizations.of(context)!.homeLoadProfileError),
              ),
            ),
          );
        }

        final l10n = AppLocalizations.of(context)!;
        final displayName =
            data.userName.isNotEmpty ? data.userName : l10n.userDefaultName;

        return Scaffold(
          backgroundColor: kPrimaryBackground,
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _TopHeroSection(
                  userName: displayName,
                  childRef: data.heroChildRef,
                  childRefs: data.childRefs,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SectionTitle(l10n.homeFamilyChildren),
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
    required this.childRefs,
  });

  final String userName;
  final DocumentReference<Map<String, dynamic>> childRef;
  final List<DocumentReference<Map<String, dynamic>>> childRefs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final isSmall = width < 380;
    final isLarge = width >= 500;

    final heroNameSize = isSmall ? 34.0 : (isLarge ? 50.0 : 44.0);
    final quickCardHeight = isSmall ? 108.0 : (isLarge ? 128.0 : 118.0);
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
                    Text(
                      l10n.homeWelcome,
                      style: const TextStyle(color: Color(0xDFFFFFFF), fontSize: 20),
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
          _ReminderCard(childRefs: childRefs),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  title: l10n.homeQuickHealthTips,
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
                  title: l10n.homeQuickVaccineCert,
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
                          fallbackChildName: l10n.childFallbackName,
                          fallbackNationalId: l10n.notAvailable,
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: cardsGap),
              Expanded(
                child: _QuickActionCard(
                  title: l10n.homeQuickBookAppointment,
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

const int _kAppointmentWhereInChunk = 10;

/// Local calendar day (ignores time-of-day for “today vs future” decisions).
DateTime _localDateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String? _appointmentChildFieldToId(dynamic raw) {
  if (raw is DocumentReference) return raw.id;
  if (raw is String && raw.isNotEmpty) {
    if (raw.contains('/')) return raw.split('/').last;
    return raw;
  }
  return null;
}

bool _isSkippedAppointmentStatus(String status) {
  switch (status) {
    case 'cancelled':
    case 'completed':
    case 'canceled':
    case 'missed':
    case 'overdue':
      return true;
    default:
      return false;
  }
}

/// Nearest **upcoming** visit: planned local date is **today or later** only.
/// Past (late) slots are ignored so the card moves to the next real future dose;
/// anything already >10 calendar days late is treated like the rest of the past
/// (never shown here).
({DateTime? bestDate, String? childDocId}) _pickNearestUpcomingHomeAppointment(
  Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  DateTime now,
) {
  final todayStart = _localDateOnly(now);
  DateTime? bestDate;
  String? childDocId;
  for (final d in docs) {
    final data = d.data();
    final status =
        (data[AppointmentFields.appointmentStatus] as String?)?.toLowerCase() ?? '';
    if (_isSkippedAppointmentStatus(status)) continue;
    final ts = data[AppointmentFields.plannedDate] as Timestamp?;
    final date = ts?.toDate();
    if (date == null) continue;
    final plannedDay = _localDateOnly(date);
    if (plannedDay.isBefore(todayStart)) continue;
    if (bestDate == null || date.isBefore(bestDate)) {
      bestDate = date;
      childDocId = _appointmentChildFieldToId(data[AppointmentFields.childId]);
    }
  }
  return (bestDate: bestDate, childDocId: childDocId);
}

DocumentReference<Map<String, dynamic>> _childRefForAppointmentChildId(
  List<DocumentReference<Map<String, dynamic>>> childRefs,
  String childDocId,
) {
  for (final c in childRefs) {
    if (c.id == childDocId) return c;
  }
  return FirebaseFirestore.instance.collection('child').doc(childDocId);
}

class _ReminderBubble extends StatelessWidget {
  const _ReminderBubble({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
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
              textAlign: TextAlign.start,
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
  }
}

class _ReminderLoadingBubble extends StatelessWidget {
  const _ReminderLoadingBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatefulWidget {
  const _ReminderCard({required this.childRefs});

  final List<DocumentReference<Map<String, dynamic>>> childRefs;

  @override
  State<_ReminderCard> createState() => _ReminderCardState();
}

class _ReminderCardState extends State<_ReminderCard> {
  final List<QuerySnapshot<Map<String, dynamic>>?> _snapshots = [];
  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>> _subscriptions = [];

  @override
  void initState() {
    super.initState();
    final refs = widget.childRefs;
    if (refs.isEmpty) return;

    final chunkCount = (refs.length + _kAppointmentWhereInChunk - 1) ~/ _kAppointmentWhereInChunk;
    for (var c = 0; c < chunkCount; c++) {
      _snapshots.add(null);
    }

    for (var c = 0; c < chunkCount; c++) {
      final start = c * _kAppointmentWhereInChunk;
      final chunk = refs.sublist(start, min(start + _kAppointmentWhereInChunk, refs.length));
      final whereIn = chunk.map(appointmentChildRefForFlutterFlow).toList();
      final index = c;
      _subscriptions.add(
        FirebaseFirestore.instance
            .collection('appointments')
            .where(AppointmentFields.childId, whereIn: whereIn)
            .snapshots()
            .listen((snap) {
          if (!mounted) return;
          setState(() => _snapshots[index] = snap);
        }),
      );
    }
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);

    if (widget.childRefs.isEmpty) {
      return _ReminderBubble(
        message: homeReminderMessage(context, bestDate: null, childName: ''),
      );
    }

    if (_snapshots.isEmpty || _snapshots.any((s) => s == null)) {
      return const _ReminderLoadingBubble();
    }

    final merged = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    for (final s in _snapshots) {
      merged.addAll(s!.docs);
    }

    final picked = _pickNearestUpcomingHomeAppointment(merged, DateTime.now());
    if (picked.bestDate == null || picked.childDocId == null) {
      return _ReminderBubble(
        message: homeReminderMessage(context, bestDate: null, childName: ''),
      );
    }

    final childRef = _childRefForAppointmentChildId(widget.childRefs, picked.childDocId!);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      key: ValueKey<String>(picked.childDocId!),
      stream: childRef.snapshots(),
      builder: (context, childSnap) {
        final childData = childSnap.data?.data() ?? {};
        final fullName = localizedChildName(locale, childData, l10n.childFallbackName);
        final shortName = localizedChildFirstName(locale, childData, fullName);
        return _ReminderBubble(
          message: homeReminderMessage(
            context,
            bestDate: picked.bestDate,
            childName: shortName,
          ),
        );
      },
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.cardColor,
    required this.cardHeight,
    required this.iconSize,
    required this.titleSize,
    required this.onTap,
  });

  final String title;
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
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        height: cardHeight,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icon, color: iconColor, size: iconSize),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: kPrimaryText,
                fontSize: titleSize,
                fontWeight: FontWeight.w800,
                height: 1.2,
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
    final l10n = AppLocalizations.of(context)!;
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
            Text(
              l10n.noChildrenLinked,
              style: const TextStyle(color: kSecondaryText, fontSize: 14),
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
            fallbackChildName: l10n.childFallbackName,
            fallbackNationalId: l10n.notAvailable,
          ),
          if (i != childRefs.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ChildInfoCard extends ConsumerWidget {
  const _ChildInfoCard({
    required this.childRef,
    required this.fallbackChildName,
    required this.fallbackNationalId,
  });

  final DocumentReference<Map<String, dynamic>> childRef;
  final String fallbackChildName;
  final String fallbackNationalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: childRef.snapshots(),
      builder: (context, childSnapshot) {
        final childData = childSnapshot.data?.data() ?? <String, dynamic>{};
        final locale = Localizations.localeOf(context);
        final fullChildName = localizedChildName(locale, childData, fallbackChildName);
        final childDisplayName =
            localizedChildFirstName(locale, childData, fullChildName);
        final nationalId = _readText(childData, const [
          'child_national_id',
          'national_id',
          'id_number',
        ], fallbackNationalId);
        final gender = (childData['child_gender'] as String?)?.trim() ?? '';
        final birthDate = _readDate(childData);
        final ageLabel = formatChildAge(context, birthDate);

        return FutureBuilder<_NextAppointmentData>(
          future: _fetchNextAppointment(
            childRef,
            l10n.vaccineDefaultName,
            Localizations.localeOf(context),
            (d) => formatMediumDate(context, d),
          ),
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
                    ref.read(selectedChildProvider.notifier).select(childRef);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChildDetailPage(
                          childRef: childRef,
                          fallbackChildName: fullChildName,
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
                                  // Fixed-height header so every card aligns the same (badge / name / avatar).
                                  SizedBox(
                                    height: isSmall ? 56 : 64,
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Align(
                                          alignment: AlignmentDirectional.centerStart,
                                          child: Container(
                                            constraints: const BoxConstraints(minHeight: 30),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: cardStatusColor.withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              next.isOverdue
                                                  ? l10n.homeStatusOverdue
                                                  : next.hasAppointment
                                                  ? l10n.homeStatusUpcoming
                                                  : l10n.homeStatusNone,
                                              style: TextStyle(
                                                color: cardStatusColor,
                                                fontSize: isSmall ? 11 : 12,
                                                fontWeight: FontWeight.w700,
                                                height: 1.15,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Align(
                                            alignment: AlignmentDirectional.centerEnd,
                                            child: ConstrainedBox(
                                              constraints: BoxConstraints(
                                                maxWidth: w * 0.52,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    childDisplayName,
                                                    maxLines: 1,
                                                    style: TextStyle(
                                                      color: kPrimaryText,
                                                      fontSize: isSmall ? 18 : 22,
                                                      fontWeight: FontWeight.w800,
                                                      height: 1.2,
                                                    ),
                                                    textAlign: TextAlign.end,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    ageLabel,
                                                    maxLines: 2,
                                                    style: TextStyle(
                                                      color: kSecondaryText,
                                                      fontSize: isSmall ? 12 : 13,
                                                      height: 1.25,
                                                    ),
                                                    textAlign: TextAlign.end,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: isSmall ? 10 : 12),
                                        // Same gender icons as child detail header (boy / girl / neutral)
                                        Container(
                                          width: isSmall ? 50 : 58,
                                          height: isSmall ? 50 : 58,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: const LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Color(0xFF2E86DE),
                                                Color(0xFF35C38F),
                                              ],
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withValues(alpha: 0.55),
                                              width: 2,
                                            ),
                                          ),
                                          child: Icon(
                                            isMaleGender(gender)
                                                ? Icons.boy_rounded
                                                : isFemaleGender(gender)
                                                    ? Icons.girl_rounded
                                                    : Icons.child_care_rounded,
                                            color: Colors.white,
                                            size: isSmall ? 30 : 34,
                                          ),
                                        ),
                                      ],
                                    ),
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
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          flex: 2,
                                          child: Text(
                                            next.hasAppointment
                                                ? next.dateLabel
                                                : l10n.dateNone,
                                            style: TextStyle(
                                              color: cardStatusColor,
                                              fontSize: isSmall ? 12 : 13,
                                              fontWeight: FontWeight.w700,
                                              height: 1.25,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.start,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          flex: 5,
                                          child: Align(
                                            alignment: AlignmentDirectional.centerEnd,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  next.hasAppointment
                                                      ? l10n.homeNextVaccine
                                                      : l10n.homeNoUpcomingApptShort,
                                                  style: TextStyle(
                                                    color: kSecondaryText,
                                                    fontSize: isSmall ? 11 : 12,
                                                    height: 1.2,
                                                  ),
                                                  textAlign: TextAlign.end,
                                                ),
                                                if (next.hasAppointment) ...[
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    next.vaccineName,
                                                    style: TextStyle(
                                                      color: kPrimaryText,
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: isSmall ? 13 : 15,
                                                      height: 1.2,
                                                    ),
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    textAlign: TextAlign.end,
                                                  ),
                                                ],
                                              ],
                                            ),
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
    String vaccineFallback,
    Locale locale,
    String Function(DateTime) formatDate,
  ) async {
    final query = await FirebaseFirestore.instance
        .collection('appointments')
        .where(
          AppointmentFields.childId,
          isEqualTo: appointmentChildRefForFlutterFlow(childReference),
        )
        .get();

    final now = DateTime.now();
    final todayStart = _localDateOnly(now);
    DateTime? bestDate;
    Map<String, dynamic>? bestData;

    for (final doc in query.docs) {
      final data = doc.data();
      final status =
          (data[AppointmentFields.appointmentStatus] as String?)?.toLowerCase() ?? '';
      if (_isSkippedAppointmentStatus(status)) continue;
      final planned = data[AppointmentFields.plannedDate] as Timestamp?;
      final date = planned?.toDate();
      if (date == null) continue;
      final plannedDay = _localDateOnly(date);
      if (plannedDay.isBefore(todayStart)) continue;
      if (bestDate == null || date.isBefore(bestDate)) {
        bestDate = date;
        bestData = data;
      }
    }

    if (bestDate == null || bestData == null) {
      return const _NextAppointmentData.empty();
    }

    final vaccineField = bestData[AppointmentFields.vaccineId];
    String vaccineName = vaccineFallback;
    if (vaccineField is DocumentReference<Map<String, dynamic>>) {
      final vaccineDoc = await vaccineField.get();
      final vaccineData = vaccineDoc.data() ?? {};
      vaccineName = localizedVaccineName(locale, vaccineData, vaccineFallback);
    } else if (vaccineField is DocumentReference) {
      final vaccineDoc = await FirebaseFirestore.instance
          .doc(vaccineField.path)
          .get();
      final vaccineData = vaccineDoc.data() ?? {};
      vaccineName = localizedVaccineName(locale, vaccineData, vaccineFallback);
    } else if (vaccineField is String && vaccineField.isNotEmpty) {
      final vaccineDoc = await FirebaseFirestore.instance
          .collection('vaccines_master')
          .doc(vaccineField)
          .get();
      final vaccineData = vaccineDoc.data() ?? {};
      vaccineName = localizedVaccineName(locale, vaccineData, vaccineFallback);
    }

    return _NextAppointmentData(
      hasAppointment: true,
      isOverdue: bestDate.isBefore(now),
      dateLabel: formatDate(bestDate),
      vaccineName: vaccineName,
    );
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
      dateLabel = '',
      vaccineName = '';

  final bool hasAppointment;
  final bool isOverdue;
  final String dateLabel;
  final String vaccineName;
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/auth_service.dart';
import '../widgets/app_ui.dart';

class CertificatePage extends StatelessWidget {
  const CertificatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الشهادة')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: AuthService().getCurrentUserProfile(),
        builder: (context, profileSnapshot) {
          final profile = profileSnapshot.data ?? {};
          final refs = _extractChildRefs(profile);
          if (refs.isEmpty) {
            return const Center(child: Text('لا يوجد أطفال مرتبطون بالحساب'));
          }
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('vaccination_history')
                .where('child_id', whereIn: refs.length > 10 ? refs.sublist(0, 10) : refs)
                .where('status', whereIn: const ['taken', 'completed'])
                .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data?.docs ?? [];
              if (docs.isEmpty) return const Center(child: Text('لا توجد شهادات متاحة'));
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                separatorBuilder: (_, i) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _CertificateCard(doc: docs[index]),
              );
            },
          );
        },
      ),
    );
  }

  List<DocumentReference<Map<String, dynamic>>> _extractChildRefs(Map<String, dynamic> profile) {
    final result = <DocumentReference<Map<String, dynamic>>>[];
    final related = profile['related_children'];
    if (related is! List) return result;
    for (final item in related) {
      if (item is DocumentReference<Map<String, dynamic>>) {
        result.add(item);
      } else if (item is DocumentReference) {
        result.add(FirebaseFirestore.instance.doc(item.path));
      } else if (item is String && item.isNotEmpty) {
        result.add(FirebaseFirestore.instance.collection('child').doc(item));
      }
    }
    return result;
  }
}

class _CertificateCard extends StatelessWidget {
  const _CertificateCard({required this.doc});
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final status = (data['status'] as String?) ?? 'completed';
    final qr = (data['qr_code_data'] as String?)?.trim();
    final date = (data['date_given'] as Timestamp?)?.toDate();
    final dateLabel = date == null
        ? 'غير محدد'
        : '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return AppCardBox(
      child: Row(
        children: [
          const Icon(Icons.verified_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('شهادة تطعيم', style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  'الحالة: $status - التاريخ: $dateLabel',
                ),
                if (qr != null && qr.isNotEmpty) const SizedBox(height: 4),
                if (qr != null && qr.isNotEmpty) Text('QR: $qr', maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


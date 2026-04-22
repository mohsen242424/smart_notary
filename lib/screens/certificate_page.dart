import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/bilingual_fields.dart';
import '../theme/brand_colors.dart';
import '../widgets/child_certificates_panel.dart';

class CertificatePage extends StatelessWidget {
  const CertificatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: kPrimaryBackground,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 24, 24, 32),
            decoration: const BoxDecoration(
              gradient: kHeroGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              boxShadow: [
                BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 10)),
              ],
            ),
            child: Text(
              l10n.certificateTitle,
              style: const TextStyle(
                color: kDeepNavy,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Expanded(
            child: uid == null
                ? Center(child: Text(l10n.pleaseSignIn))
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('child')
                        .where('parent_uid', isEqualTo: uid)
                        .snapshots(),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final docs = snap.data?.docs ?? [];
                      if (docs.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.child_care_outlined,
                                  color: kSecondaryText.withValues(alpha: 0.45),
                                  size: 56,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.noChildrenLinked,
                                  style: TextStyle(
                                    color: kSecondaryText.withValues(alpha: 0.9),
                                    fontSize: 15,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        itemCount: docs.length,
                        separatorBuilder: (context, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final ref = doc.reference;
                          final name = _childDisplayName(context, doc.data());
                          return _ChildCertificatePickCard(
                            l10n: l10n,
                            childName: name,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => _ChildCertificatesScreen(
                                    childRef: ref,
                                    childName: name,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

String _childDisplayName(BuildContext context, Map<String, dynamic> data) {
  final l10n = AppLocalizations.of(context)!;
  return localizedChildName(
    Localizations.localeOf(context),
    data,
    l10n.childFallbackName,
  );
}

class _ChildCertificatePickCard extends StatelessWidget {
  const _ChildCertificatePickCard({
    required this.l10n,
    required this.childName,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final String childName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F2FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: kPrimaryBlue,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        childName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: kPrimaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.viewVaccineCertificates,
                        style: TextStyle(
                          fontSize: 13,
                          color: kSecondaryText.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_left_rounded,
                  color: kSecondaryText.withValues(alpha: 0.5),
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChildCertificatesScreen extends StatelessWidget {
  const _ChildCertificatesScreen({
    required this.childRef,
    required this.childName,
  });

  final DocumentReference<Map<String, dynamic>> childRef;
  final String childName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryBackground,
      appBar: AppBar(title: Text(childName)),
      body: ChildCertificatesPanel(childRef: childRef),
    );
  }
}

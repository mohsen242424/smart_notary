import 'package:flutter/material.dart';
import '../widgets/app_ui.dart';

class TipsPage extends StatelessWidget {
  const TipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نصائح')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _TipItem(
            title: 'نصيحة تجريبية 1',
            text: 'احرص على متابعة جدول المطاعيم في موعده.',
          ),
          SizedBox(height: 10),
          _TipItem(
            title: 'نصيحة تجريبية 2',
            text: 'راجع المركز الصحي عند ظهور أي أعراض غير معتادة.',
          ),
          SizedBox(height: 10),
          _TipItem(
            title: 'نصيحة تجريبية 3',
            text: 'احتفظ بنسخة من الشهادة الصحية في الهاتف.',
          ),
        ],
      ),
    );
  }
}

class _TipItem extends StatelessWidget {
  const _TipItem({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCardBox(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(text, style: const TextStyle(color: Color(0xFF5E6670))),
        ],
      ),
    );
  }
}


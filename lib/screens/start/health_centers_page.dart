import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../theme/brand_colors.dart';
import '../../widgets/app_ui.dart';

/// عمان — الإحداثيات حسب طلب المشروع.
const LatLng kAmmanCenter = LatLng(31.9454, 35.9284);

class HealthCentersPage extends StatefulWidget {
  const HealthCentersPage({super.key});

  @override
  State<HealthCentersPage> createState() => _HealthCentersPageState();
}

class _HealthCentersPageState extends State<HealthCentersPage> {
  GoogleMapController? _mapController;
  bool _locationAllowed = false;
  String? _locationMessage;
  LatLng? _userLatLng;

  static const CameraPosition _kInitialAmman = CameraPosition(
    target: kAmmanCenter,
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareLocation());
  }

  Future<void> _prepareLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      if (mounted) {
        setState(() {
          _locationMessage =
              'خدمة الموقع غير مفعّلة على الجهاز. يمكنك استخدام الخريطة والتمرير يدوياً.';
        });
      }
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (!mounted) return;

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        _locationAllowed = false;
        _locationMessage =
            'لم يُمنح إذن الموقع. الخريطة تظهر عمان؛ يمكنك تفعيل الموقع من إعدادات التطبيق لإظهار موقعك.';
      });
      return;
    }

    setState(() {
      _locationAllowed = true;
      _locationMessage = null;
    });

    try {
      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      final ll = LatLng(pos.latitude, pos.longitude);
      setState(() => _userLatLng = ll);
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(ll, 13),
      );
    } catch (_) {
      // البقاء على عمان الافتراضية
    }
  }

  void _onMapCreated(GoogleMapController c) {
    _mapController = c;
    final u = _userLatLng;
    if (u != null) {
      c.animateCamera(CameraUpdate.newLatLngZoom(u, 13));
    }
  }

  @override
  void dispose() {
    _mapController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    final mapHeight = (h * 0.36).clamp(220.0, 340.0);
    final bottomPad = MediaQuery.paddingOf(context).bottom + 8;

    return Scaffold(
      backgroundColor: kPrimaryBackground,
      appBar: AppBar(
        title: const Text('المراكز الصحية'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: mapHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: GoogleMap(
                  initialCameraPosition: _kInitialAmman,
                  myLocationEnabled: _locationAllowed,
                  myLocationButtonEnabled: _locationAllowed,
                  mapToolbarEnabled: false,
                  compassEnabled: true,
                  zoomControlsEnabled: true,
                  onMapCreated: _onMapCreated,
                ),
              ),
            ),
          ),
          if (_locationMessage != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: AppHintBanner(message: _locationMessage!, error: false),
            ),
          ],
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPad),
              children: [
                Text(
                  'دليل تطعيم الأطفال في المراكز الصحية',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 8),
                Text(
                  'هذه المعلومات مخصصة لقسم «الأمومة والطفولة» داخل المراكز الصحية، وهو القسم المسؤول عن المطاعيم.',
                  style: TextStyle(
                    color: kSecondaryText,
                    fontSize: 14,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 20),
                _GuideCard(
                  icon: Icons.schedule_rounded,
                  title: 'أوقات تقديم المطاعيم',
                  paragraphs: const [
                    'تختلف مواعيد التطعيم قليلاً عن دوام المركز العام، لضمان جودة اللقاحات.',
                    'الأيام: من الأحد إلى الأربعاء (غالباً ما يكون يوم الخميس مخصصاً للجرد أو الحالات الطارئة فقط في بعض المراكز).',
                    'الساعات: من الساعة 8:30 صباحاً حتى الساعة 1:00 ظهراً (يُفضل الحضور مبكراً لأن بعض المطعومات تُفتح في «فيالات» جماعية وتحتاج عدداً معيناً من الأطفال).',
                  ],
                ),
                const SizedBox(height: 12),
                _GuideCard(
                  icon: Icons.folder_open_rounded,
                  title: 'الوثائق المطلوبة',
                  paragraphs: const [
                    'عند التوجه للمركز، يجب إحضار ما يلي لضمان تسجيل المطعوم في نظام «حكيم»:',
                    '• كُتيب المطاعيم (الكرت الأخضر): الوثيقة الأهم لتسجيل الجرعة وتحديد موعد الجرعة القادمة.',
                    '• الرقم الوطني للطفل (شهادة الميلاد) لتحديث بياناته على النظام الإلكتروني.',
                    '• هوية ولي الأمر للتحقق من البيانات.',
                  ],
                ),
                const SizedBox(height: 12),
                _GuideCard(
                  icon: Icons.payments_outlined,
                  title: 'التكلفة والفئات المستهدفة',
                  paragraphs: const [
                    'مجانية بالكامل: المطاعيم ضمن «البرنامج الوطني للتطعيم» مجانية 100٪ لجميع الأطفال المتواجدين على أرض المملكة (الأردنيين وغير الأردنيين).',
                    'مكان التطعيم: يتم التطعيم في أقرب مركز صحي لسكنك (شامل أو أولي)، ولا يشترط المركز الذي وُلد فيه الطفل.',
                  ],
                ),
                const SizedBox(height: 12),
                _GuideCard(
                  icon: Icons.lightbulb_outline_rounded,
                  title: 'نصائح للأهل',
                  paragraphs: const [
                    'الحالة الصحية: أخبري الممرضة إذا كان الطفل يعاني من حرارة مرتفعة (أكثر من 38.5 درجة) أو يأخذ مضاداً حيوياً قبل التطعيم.',
                    'الأعراض الجانبية: من الطبيعي ظهور حرارة بسيطة أو تورم مكان الإبرة؛ استشيري الممرضة عن جرعة «الباراسيتامول» المناسبة لعمر ووزن طفلك.',
                    'التأجيل: إذا فاتك موعد المطعوم لظرف ما، لا تنتظري الموعد القادم فقط، بل توجهي للمركز في أقرب وقت لتعديل الجدول.',
                  ],
                ),
                const SizedBox(height: 12),
                _GuideCard(
                  icon: Icons.local_hospital_outlined,
                  title: 'أنواع المراكز التي توفر المطعوم',
                  paragraphs: const [
                    'ليس كل بناء طبي يقدم مطاعيم — تأكدي أن المركز هو:',
                    '• مركز صحي شامل: متوفر دائماً.',
                    '• مركز صحي أولي: متوفر دائماً.',
                    '• المراكز الفرعية: يتوفر المطعوم في أيام محددة فقط في الأسبوع؛ يُفضل التأكد من المركز قبل الزيارة.',
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.icon,
    required this.title,
    required this.paragraphs,
  });

  final IconData icon;
  final String title;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    return AppCardBox(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: kPrimaryBlue, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < paragraphs.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Text(
              paragraphs[i],
              style: const TextStyle(
                color: kSecondaryText,
                fontSize: 14,
                height: 1.5,
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ],
      ),
    );
  }
}

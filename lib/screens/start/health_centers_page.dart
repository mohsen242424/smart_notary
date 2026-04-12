import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/long_copy.dart';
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
    final l10n = AppLocalizations.of(context)!;
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      if (mounted) {
        setState(() {
          _locationMessage = l10n.healthLocationServicesOff;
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
        _locationMessage = l10n.healthLocationDenied;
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
    final l10n = AppLocalizations.of(context)!;
    final h = MediaQuery.sizeOf(context).height;
    final mapHeight = (h * 0.36).clamp(220.0, 340.0);
    final bottomPad = MediaQuery.paddingOf(context).bottom + 8;

    return Scaffold(
      backgroundColor: kPrimaryBackground,
      appBar: AppBar(
        title: Text(l10n.healthCentersTitle),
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
                  l10n.healthGuideTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.healthGuideIntro,
                  style: TextStyle(
                    color: kSecondaryText,
                    fontSize: 14,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 20),
                _GuideCard(
                  icon: Icons.schedule_rounded,
                  title: LongCopy.of(context, 'health_times_title'),
                  paragraphs: LongCopy.lines(context, 'health_times_body'),
                ),
                const SizedBox(height: 12),
                _GuideCard(
                  icon: Icons.folder_open_rounded,
                  title: LongCopy.of(context, 'health_docs_title'),
                  paragraphs: LongCopy.lines(context, 'health_docs_body'),
                ),
                const SizedBox(height: 12),
                _GuideCard(
                  icon: Icons.payments_outlined,
                  title: LongCopy.of(context, 'health_cost_title'),
                  paragraphs: LongCopy.lines(context, 'health_cost_body'),
                ),
                const SizedBox(height: 12),
                _GuideCard(
                  icon: Icons.lightbulb_outline_rounded,
                  title: LongCopy.of(context, 'health_parents_title'),
                  paragraphs: LongCopy.lines(context, 'health_parents_body'),
                ),
                const SizedBox(height: 12),
                _GuideCard(
                  icon: Icons.local_hospital_outlined,
                  title: LongCopy.of(context, 'health_types_title'),
                  paragraphs: LongCopy.lines(context, 'health_types_body'),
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
                  textAlign: TextAlign.start,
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
              textAlign: TextAlign.start,
            ),
          ],
        ],
      ),
    );
  }
}

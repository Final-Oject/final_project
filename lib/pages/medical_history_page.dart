import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/sehatku_theme.dart';
import '../widgets/wellness_widgets.dart';

class MedicalHistoryPage extends StatefulWidget {
  const MedicalHistoryPage({
    super.key,
    required this.onProfileTap,
    required this.onNotificationsTap,
    required this.onBookAppointment,
  });

  final VoidCallback onProfileTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onBookAppointment;

  @override
  State<MedicalHistoryPage> createState() => _MedicalHistoryPageState();
}

class _MedicalHistoryPageState extends State<MedicalHistoryPage> {
  // Interactive BMI Calculator State
  double _heightCm = 163;
  double _weightKg = 54;
  int _selectedTrendIndex = 0;

  double get _bmi {
    final hMeters = _heightCm / 100.0;
    return _weightKg / math.max(0.5, hMeters * hMeters);
  }

  ({String label, Color color, Color surface, String advice}) get _bmiCategory {
    final val = _bmi;
    if (val < 18.5) {
      return (
        label: 'Berat Kurang',
        color: SehatkuColors.skyCerulean,
        surface: SehatkuColors.skySurface,
        advice: 'Tingkatkan asupan nutrisi padat gizi dan protein seimbang.',
      );
    }
    if (val < 25.0) {
      return (
        label: 'Ideal & Proporsional',
        color: SehatkuColors.primaryTeal,
        surface: SehatkuColors.softTint,
        advice: 'Pertahankan pola makan seimbang dan aktivitas fisik rutin.',
      );
    }
    if (val < 30.0) {
      return (
        label: 'Berat Lebih',
        color: SehatkuColors.champagneGold,
        surface: SehatkuColors.goldSurface,
        advice: 'Kombinasikan jalan cepat 30 menit/hari dengan kontrol porsi.',
      );
    }
    return (
      label: 'Perlu Perhatian Medis',
      color: SehatkuColors.coralAlert,
      surface: SehatkuColors.coralSurface,
      advice: 'Konsultasikan program manajemen berat badan bersama dokter.',
    );
  }

  static const _vitalTrends = [
    (
      title: 'Detak Jantung Istirahat',
      unit: 'bpm',
      current: '72',
      status: 'Optimal',
      points: [74.0, 71.0, 75.0, 70.0, 73.0, 72.0, 72.0],
      labels: ['Kam', 'Jum', 'Sab', 'Min', 'Sen', 'Sel', 'Rab'],
      color: Color(0xFFE56B6F),
    ),
    (
      title: 'Kualitas Tidur Malam',
      unit: 'jam',
      current: '7.6',
      status: 'Sangat Baik',
      points: [6.8, 7.2, 8.0, 7.9, 7.1, 7.4, 7.6],
      labels: ['Kam', 'Jum', 'Sab', 'Min', 'Sen', 'Sel', 'Rab'],
      color: Color(0xFF4F6BED),
    ),
    (
      title: 'Skor Kebugaran Harian',
      unit: '/100',
      current: '92',
      status: 'Prima',
      points: [84.0, 86.0, 89.0, 91.0, 88.0, 90.0, 92.0],
      labels: ['Kam', 'Jum', 'Sab', 'Min', 'Sen', 'Sel', 'Rab'],
      color: Color(0xFF117F73),
    ),
  ];

  static const _medicalRecords = [
    (
      date: '24 Nov 2026',
      title: 'Medical Check-Up Tahunan Eksekutif',
      doctor: 'dr. Maya Putri • Klinik Utama Sehatku',
      badge: 'Normal',
      summary:
          'Profil lipid, glukosa darah puasa (89 mg/dL), dan fungsi ginjal berada dalam rentang rujukan optimal.',
      icon: Icons.verified_user_rounded,
      color: SehatkuColors.primaryTeal,
    ),
    (
      date: '10 Okt 2026',
      title: 'Evaluasi Kardiovaskular & EKG',
      doctor: 'dr. Arman Wijaya, Sp.JP • Poli Jantung',
      badge: 'Stabil',
      summary:
          'Irama sinus reguler 72 bpm, tekanan darah 118/78 mmHg. Disarankan olahraga aerobik ringan 3x seminggu.',
      icon: Icons.monitor_heart_rounded,
      color: SehatkuColors.royalIndigo,
    ),
    (
      date: '18 Agu 2026',
      title: 'Vaksinasi Influenza Kuadrivalen',
      doctor: 'Layanan Imunisasi Dewasa',
      badge: 'Terlindungi',
      summary:
          'Dosis tahunan diberikan tanpa reaksi ikutan pasca imunisasi. Jadwal penguat berikutnya Agustus 2027.',
      icon: Icons.vaccines_rounded,
      color: SehatkuColors.champagneGold,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final trend = _vitalTrends[_selectedTrendIndex];
    final bmiInfo = _bmiCategory;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isWide ? 36 : 20, 20, isWide ? 36 : 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  if (!isWide) const SehatkuBrand(compact: true),
                  if (!isWide) const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Riwayat & Analitik Kesehatan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isWide ? 24 : 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: SehatkuColors.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Pantau biometrik, indeks massa tubuh, dan arsip klinis Anda',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: SehatkuColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onNotificationsTap,
                    tooltip: 'Notifikasi',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      minimumSize: const Size(44, 44),
                      side: const BorderSide(color: SehatkuColors.mistBorder),
                    ),
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: SehatkuColors.inkPrimary,
                    ),
                  ),
                  if (!isWide) const SizedBox(width: 8),
                  if (!isWide) SehatkuProfileAvatar(onTap: widget.onProfileTap),
                ],
              ),
              const SizedBox(height: 24),

              // Executive Health Score Banner
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isWide ? 28 : 20),
                decoration: BoxDecoration(
                  gradient: SehatkuColors.executiveGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: SehatkuColors.elevatedShadow,
                ),
                child: Stack(
                  children: [
                    const Positioned(
                      right: -30,
                      top: -40,
                      child: AmbientGlow(size: 180, opacity: 0.16),
                    ),
                    Wrap(
                      spacing: 24,
                      runSpacing: 18,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.shield_rounded,
                                      size: 13,
                                      color: SehatkuColors.mintGlow,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'LAPORAN VITALITAS MINGGUAN',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Indeks Kebugaran Anda Prima (92/100)',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Detak jantung istirahat, tekanan darah, dan pola tidur konsisten dalam batas sehat minggu ini.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.86),
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: widget.onBookAppointment,
                          icon: const Icon(
                            Icons.calendar_month_rounded,
                            size: 18,
                          ),
                          label: const Text('Jadwalkan Cek Lab'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: SehatkuColors.deepForest,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Two-column layout: Biometric Trend Chart + Interactive BMI Calculator
              LayoutBuilder(
                builder: (context, constraints) {
                  final wideGrid = constraints.maxWidth >= 780;
                  final colWidth = wideGrid
                      ? (constraints.maxWidth - 20) / 2
                      : constraints.maxWidth;

                  return Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      // Biometric Trend Card
                      SizedBox(
                        width: colWidth,
                        child: ExecutiveCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Tren Biometrik 7 Hari',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: SehatkuColors.inkPrimary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: SehatkuColors.softTint,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      trend.status,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: SehatkuColors.primaryTeal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (
                                      var i = 0;
                                      i < _vitalTrends.length;
                                      i++
                                    ) ...[
                                      if (i > 0) const SizedBox(width: 8),
                                      ChoiceChip(
                                        label: Text(
                                          _vitalTrends[i].title.split(' ').take(2).join(' '),
                                        ),
                                        selected: _selectedTrendIndex == i,
                                        showCheckmark: false,
                                        onSelected: (_) => setState(
                                          () => _selectedTrendIndex = i,
                                        ),
                                        labelStyle: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: _selectedTrendIndex == i
                                              ? Colors.white
                                              : SehatkuColors.inkSecondary,
                                        ),
                                        backgroundColor:
                                            SehatkuColors.subtleSurface,
                                        selectedColor:
                                            SehatkuColors.primaryTeal,
                                        side: BorderSide(
                                          color: _selectedTrendIndex == i
                                              ? SehatkuColors.primaryTeal
                                              : SehatkuColors.mistBorder,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    trend.current,
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w900,
                                      color: SehatkuColors.inkPrimary,
                                      letterSpacing: -0.8,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    trend.unit,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: SehatkuColors.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 120,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _SparklineChartPainter(
                                    points: trend.points,
                                    color: trend.color,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  for (final day in trend.labels)
                                    Text(
                                      day,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: SehatkuColors.inkMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Interactive BMI Calculator
                      SizedBox(
                        width: colWidth,
                        child: ExecutiveCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Kalkulator BMI Interaktif',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: SehatkuColors.inkPrimary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: bmiInfo.surface,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      bmiInfo.label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: bmiInfo.color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: SehatkuColors.subtleSurface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: SehatkuColors.mistBorder,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      _bmi.toStringAsFixed(1),
                                      style: TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w900,
                                        color: bmiInfo.color,
                                        letterSpacing: -0.8,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        bmiInfo.advice,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: SehatkuColors.inkSecondary,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Tinggi Badan',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: SehatkuColors.inkSecondary,
                                    ),
                                  ),
                                  Text(
                                    '${_heightCm.round()} cm',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: SehatkuColors.primaryTeal,
                                    ),
                                  ),
                                ],
                              ),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: SehatkuColors.primaryTeal,
                                  inactiveTrackColor: SehatkuColors.softTint,
                                  thumbColor: SehatkuColors.regalTeal,
                                ),
                                child: Slider(
                                  value: _heightCm,
                                  min: 135,
                                  max: 205,
                                  onChanged: (v) =>
                                      setState(() => _heightCm = v),
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Berat Badan',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: SehatkuColors.inkSecondary,
                                    ),
                                  ),
                                  Text(
                                    '${_weightKg.round()} kg',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: SehatkuColors.primaryTeal,
                                    ),
                                  ),
                                ],
                              ),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: SehatkuColors.primaryTeal,
                                  inactiveTrackColor: SehatkuColors.softTint,
                                  thumbColor: SehatkuColors.regalTeal,
                                ),
                                child: Slider(
                                  value: _weightKg,
                                  min: 35,
                                  max: 130,
                                  onChanged: (v) =>
                                      setState(() => _weightKg = v),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 28),
              const Text(
                'Arsip Rekam Medis & Imunisasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: SehatkuColors.inkPrimary,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 14),
              for (final record in _medicalRecords) ...[
                ExecutiveCard(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: record.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(record.icon, color: record.color, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  record.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: SehatkuColors.inkPrimary,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: record.color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    record.badge,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: record.color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${record.date} • ${record.doctor}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: SehatkuColors.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              record.summary,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: SehatkuColors.inkSecondary,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SparklineChartPainter extends CustomPainter {
  const _SparklineChartPainter({
    required this.points,
    required this.color,
  });

  final List<double> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || size.width <= 0 || size.height <= 0) return;

    final minVal = points.reduce(math.min);
    final maxVal = points.reduce(math.max);
    final range = math.max(1.0, maxVal - minVal);

    // Subtle horizontal reference lines
    final gridPaint = Paint()
      ..color = const Color(0xFFEAF1EF)
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = size.height * (0.15 + i * 0.35);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final coords = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = (size.width * i) / (points.length - 1);
      final normalized = (points[i] - minVal) / range;
      final y = size.height * 0.82 - (normalized * size.height * 0.62);
      coords.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 0; i < coords.length - 1; i++) {
      final p0 = coords[i];
      final p1 = coords[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(coords.last.dx, size.height)
      ..lineTo(coords.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          color.withValues(alpha: 0.25),
          color.withValues(alpha: 0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, strokePaint);

    for (var i = 0; i < coords.length; i++) {
      final isLast = i == coords.length - 1;
      canvas.drawCircle(
        coords[i],
        isLast ? 5.5 : 3.5,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        coords[i],
        isLast ? 4.0 : 2.5,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparklineChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.color != color;
  }
}

import 'package:flutter/material.dart';
import '../theme/sehatku_theme.dart';

/// Shared Brand Mark with prestigious Deep Emerald crest and verified badge.
class SehatkuBrand extends StatelessWidget {
  const SehatkuBrand({
    super.key,
    this.compact = false,
    this.light = false,
  });

  final bool compact;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: light
                ? const LinearGradient(
                    colors: [Colors.white, Color(0xFFE6F7F4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : SehatkuColors.executiveGradient,
            borderRadius: BorderRadius.circular(13),
            boxShadow: light
                ? const [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ]
                : SehatkuColors.glowShadow(SehatkuColors.primaryTeal),
          ),
          child: Icon(
            Icons.favorite_rounded,
            color: light ? SehatkuColors.regalTeal : Colors.white,
            size: 21,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 11),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Sehatku',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: light ? Colors.white : SehatkuColors.inkPrimary,
                  ),
                ),
                Text(
                  'CLINICAL WELLNESS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: light
                        ? Colors.white.withValues(alpha: 0.78)
                        : SehatkuColors.primaryTeal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Refined Profile Avatar with subtle luxury ring.
class SehatkuProfileAvatar extends StatelessWidget {
  const SehatkuProfileAvatar({
    super.key,
    required this.onTap,
    this.radius = 22,
    this.iconSize = 21,
    this.tooltip = 'Buka profil',
    this.initials,
  });

  final VoidCallback onTap;
  final double radius;
  final double iconSize;
  final String tooltip;
  final String? initials;

  @override
  Widget build(BuildContext context) {
    final trimmed = initials?.trim() ?? '';
    return Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              SehatkuColors.vibrantEmerald.withValues(alpha: 0.55),
              SehatkuColors.primaryTeal.withValues(alpha: 0.18),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Material(
          color: SehatkuColors.softTint,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: radius * 2 - 4,
              height: radius * 2 - 4,
              child: Center(
                child: trimmed.isNotEmpty
                    ? Text(
                        trimmed,
                        style: TextStyle(
                          color: SehatkuColors.regalTeal,
                          fontWeight: FontWeight.w800,
                          fontSize: iconSize * 0.62,
                        ),
                      )
                    : Icon(
                        Icons.person_rounded,
                        color: SehatkuColors.regalTeal,
                        size: iconSize,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive Daily Wellness & Hydration + Medication Tracker widget.
class DailyWellnessTracker extends StatelessWidget {
  const DailyWellnessTracker({
    super.key,
    required this.waterGlasses,
    required this.waterGoal,
    required this.onAddWater,
    required this.onRemoveWater,
    required this.takenMedicationIds,
    required this.onToggleMedication,
    required this.onOpenHistory,
  });

  final int waterGlasses;
  final int waterGoal;
  final VoidCallback onAddWater;
  final VoidCallback onRemoveWater;
  final Set<int> takenMedicationIds;
  final ValueChanged<int> onToggleMedication;
  final VoidCallback onOpenHistory;

  static const medications = [
    (
      id: 1,
      name: 'Vitamin D3 1000 IU',
      schedule: 'Pagi • Sesudah makan',
      icon: Icons.wb_sunny_rounded,
      color: Color(0xFFD99B26),
    ),
    (
      id: 2,
      name: 'Omega-3 Fish Oil',
      schedule: 'Siang • Bersama makan siang',
      icon: Icons.favorite_border_rounded,
      color: Color(0xFF117F73),
    ),
    (
      id: 3,
      name: 'Magnesium Glycinate',
      schedule: 'Malam • 21:00 WIB',
      icon: Icons.bedtime_outlined,
      color: Color(0xFF4F6BED),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final progress = (waterGlasses / waterGoal).clamp(0.0, 1.0);
    final completedMeds = takenMedicationIds.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCols = constraints.maxWidth >= 560;
        final cardWidth = twoCols
            ? (constraints.maxWidth - 16) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            // Hydration Card
            SizedBox(
              width: cardWidth,
              child: ExecutiveCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: SehatkuColors.skySurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.water_drop_rounded,
                            color: SehatkuColors.skyCerulean,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Target Hidrasi Harian',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: SehatkuColors.inkPrimary,
                                ),
                              ),
                              Text(
                                '${waterGlasses * 250} ml dari ${waterGoal * 250} ml',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: SehatkuColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: SehatkuColors.skySurface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$waterGlasses/$waterGoal gelas',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: SehatkuColors.skyCerulean,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE7F2F8),
                        valueColor: const AlwaysStoppedAnimation(
                          SehatkuColors.skyCerulean,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            waterGlasses >= waterGoal
                                ? 'Target cairan hari ini tercapai!'
                                : '${waterGoal - waterGlasses} gelas lagi menuju optimal',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: SehatkuColors.inkSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _HydrationButton(
                          icon: Icons.remove_rounded,
                          tooltip: 'Kurangi gelas air',
                          onTap: waterGlasses > 0 ? onRemoveWater : null,
                        ),
                        const SizedBox(width: 6),
                        _HydrationButton(
                          icon: Icons.add_rounded,
                          tooltip: 'Tambah gelas air',
                          filled: true,
                          onTap: waterGlasses < 16 ? onAddWater : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Daily Supplements / Medication Checklist
            SizedBox(
              width: cardWidth,
              child: ExecutiveCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: SehatkuColors.softTint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.medication_rounded,
                            color: SehatkuColors.primaryTeal,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pengingat Suplemen',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: SehatkuColors.inkPrimary,
                                ),
                              ),
                              Text(
                                '$completedMeds dari ${medications.length} terjadwal selesai',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: SehatkuColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: onOpenHistory,
                          style: TextButton.styleFrom(
                            foregroundColor: SehatkuColors.primaryTeal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Rekam Medis',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < medications.length; i++) ...[
                      if (i > 0) const SizedBox(height: 7),
                      _MedicationItemTile(
                        name: medications[i].name,
                        schedule: medications[i].schedule,
                        color: medications[i].color,
                        taken: takenMedicationIds.contains(medications[i].id),
                        onTap: () => onToggleMedication(medications[i].id),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HydrationButton extends StatelessWidget {
  const _HydrationButton({
    required this.icon,
    required this.tooltip,
    this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled
            ? (onTap != null
                  ? SehatkuColors.skyCerulean
                  : const Color(0xFFD5E3EC))
            : SehatkuColors.subtleSurface,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: filled
                  ? null
                  : Border.all(color: SehatkuColors.mistBorder),
            ),
            child: Icon(
              icon,
              size: 18,
              color: filled
                  ? Colors.white
                  : (onTap != null
                        ? SehatkuColors.inkPrimary
                        : SehatkuColors.inkSubtle),
            ),
          ),
        ),
      ),
    );
  }
}

class _MedicationItemTile extends StatelessWidget {
  const _MedicationItemTile({
    required this.name,
    required this.schedule,
    required this.color,
    required this.taken,
    required this.onTap,
  });

  final String name;
  final String schedule;
  final Color color;
  final bool taken;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: taken ? const Color(0xFFF3FAF8) : SehatkuColors.subtleSurface,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Icon(
                taken
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 19,
                color: taken ? SehatkuColors.primaryTeal : color,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        decoration: taken ? TextDecoration.lineThrough : null,
                        color: taken
                            ? SehatkuColors.inkMuted
                            : SehatkuColors.inkPrimary,
                      ),
                    ),
                    Text(
                      schedule,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: SehatkuColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

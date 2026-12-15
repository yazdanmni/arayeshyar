import 'dart:io';

import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../jalali_utils.dart';
import 'glass.dart';
import 'icons.dart';

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.photo = '', this.size = 46});

  final String name;
  final String photo;
  final double size;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '؟';
    if (parts.length == 1) return parts.first.characters.first;
    return '${parts.first.characters.first}${parts[1].characters.first}';
  }

  @override
  Widget build(BuildContext context) {
    final file = photo.isNotEmpty ? File(photo) : null;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3C3A8F), Color(0xFF6A3D8F)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.26), width: 1.2),
        image: file != null && file.existsSync()
            ? DecorationImage(image: FileImage(file), fit: BoxFit.cover)
            : null,
      ),
      child: file != null && file.existsSync()
          ? null
          : Center(
              child: Text(
                _initials,
                style: T.body.copyWith(
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
            ),
    );
  }
}

class ApptCard extends StatelessWidget {
  const ApptCard({
    super.key,
    required this.appt,
    this.onTap,
    this.showDate = false,
    this.compact = false,
  });

  final Appt appt;
  final VoidCallback? onTap;
  final bool showDate;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = appt.status.color;
    return GlassPanel(
      radius: 20,
      blur: 18,
      tint: 0.05,
      borderOpacity: 0.12,
      padding: EdgeInsets.fromLTRB(14, compact ? 11 : 13, 12, compact ? 11 : 13),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 3.5,
            height: compact ? 38 : 46,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 11),
          SizedBox(
            width: 74,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(clock(appt.start),
                    style: T.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                StatusPill(label: appt.status.label, color: color),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(appt.customerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.h3.copyWith(fontSize: 14)),
                const SizedBox(height: 3),
                Text(
                  '${appt.serviceName} • ${durLabel(appt.duration)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.cap.copyWith(fontSize: 11.5),
                ),
                if (showDate) ...[
                  const SizedBox(height: 2),
                  Text(jDateFull(appt.dateTime),
                      style: T.cap.copyWith(fontSize: 11, color: C.ink3)),
                ],
              ],
            ),
          ),
          if (onTap != null)
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: AppIcon(Hi.chevronForward, size: 17, color: C.ink3),
            ),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.unit = 'تومان',
    this.color = C.ink,
    this.icon,
    this.hint,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;
  final AppIconData? icon;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 20,
      blur: 18,
      tint: 0.045,
      borderOpacity: 0.11,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                AppIcon(icon!, size: 11, color: C.ink3),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.cap.copyWith(fontSize: 11.5)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: T.body.copyWith(
                    fontSize: 16.5, fontWeight: FontWeight.w700, color: color)),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(hint ?? unit,
                maxLines: 1,
                style: T.cap.copyWith(fontSize: 11, color: C.ink3)),
          ),
        ],
      ),
    );
  }
}

class ToolTile extends StatelessWidget {
  const ToolTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.color = C.accent,
    this.onTap,
    this.trailingText,
  });

  final AppIconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final VoidCallback? onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 20,
      blur: 18,
      tint: 0.05,
      borderOpacity: 0.12,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: color.withValues(alpha: 0.14),
              border: Border.all(color: color.withValues(alpha: 0.28)),
            ),
            child: AppIcon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(title, style: T.h3.copyWith(fontSize: 14)),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.cap.copyWith(fontSize: 11.5)),
                ],
              ],
            ),
          ),
          if (trailingText != null) ...[
            const SizedBox(width: 8),
            Text(trailingText!,
                style: T.cap.copyWith(fontSize: 11.5, color: color)),
          ],
          const SizedBox(width: 4),
          const AppIcon(Hi.chevronForward, size: 17, color: C.ink3),
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: T.cap.copyWith(fontSize: 12)),
          const Spacer(),
          Text(value,
              style: T.body.copyWith(
                  fontSize: 12.5, fontWeight: FontWeight.w600, color: color ?? C.ink)),
        ],
      ),
    );
  }
}

/// Rounded square icon container
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.color = C.accent,
    this.size = 40,
    this.radius = 13,
  });

  final AppIconData icon;
  final Color color;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color.withValues(alpha: 0.26)),
      ),
      child: AppIcon(icon, size: size * 0.42, color: color),
    );
  }
}

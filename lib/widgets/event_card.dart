import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_theme.dart';
import '../models/models.dart';

class EventCard extends StatelessWidget {
  final Evento evento;
  final EstadoAsistencia? miEstado;
  final int countVoy;
  final int countTalVez;
  final int countNoPuedo;
  final ValueChanged<EstadoAsistencia> onSelectEstado;

  const EventCard({
    super.key,
    required this.evento,
    required this.miEstado,
    required this.countVoy,
    required this.countTalVez,
    required this.countNoPuedo,
    required this.onSelectEstado,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fechaFormateada = DateFormat('dd MMM yyyy · HH:mm').format(evento.fecha);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        DateFormat('dd').format(evento.fecha),
                        style: textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        DateFormat('MMM').format(evento.fecha).toUpperCase(),
                        style: textTheme.labelMedium?.copyWith(
                          color: const Color(0xFF9A6A10),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(evento.titulo, style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_outlined,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(fechaFormateada, style: textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.place_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              evento.lugar,
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(evento.descripcion, style: textTheme.bodyMedium),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _RsvpButton(
                    label: 'Voy ($countVoy)',
                    icon: Icons.check_circle_outline,
                    selected: miEstado == EstadoAsistencia.voy,
                    activeColor: AppColors.statusApproved,
                    activeBg: AppColors.statusApprovedBg,
                    onTap: () => onSelectEstado(EstadoAsistencia.voy),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RsvpButton(
                    label: 'Tal vez ($countTalVez)',
                    icon: Icons.help_outline,
                    selected: miEstado == EstadoAsistencia.talVez,
                    activeColor: AppColors.statusPending,
                    activeBg: AppColors.statusPendingBg,
                    onTap: () => onSelectEstado(EstadoAsistencia.talVez),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RsvpButton(
                    label: 'No puedo ($countNoPuedo)',
                    icon: Icons.cancel_outlined,
                    selected: miEstado == EstadoAsistencia.noPuedo,
                    activeColor: AppColors.statusDeclined,
                    activeBg: AppColors.statusDeclinedBg,
                    onTap: () => onSelectEstado(EstadoAsistencia.noPuedo),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RsvpButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final Color activeBg;
  final VoidCallback onTap;

  const _RsvpButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.activeBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? activeBg : AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? activeColor : AppColors.divider,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? activeColor : AppColors.textSecondary,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? activeColor : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

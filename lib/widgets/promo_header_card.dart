import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_theme.dart';
import '../models/models.dart';

class PromoHeaderCard extends StatelessWidget {
  final Colegio colegio;
  final Promocion promocion;
  final Seccion? seccion;
  final bool esDelegado;

  const PromoHeaderCard({
    super.key,
    required this.colegio,
    required this.promocion,
    required this.seccion,
    required this.esDelegado,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(45),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'PROMO ${promocion.anioEgreso}',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                if (seccion != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(35),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      seccion!.nombreSeccion,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                if (esDelegado)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondarySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          size: 13,
                          color: Color(0xFF8B5E0A),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Delegado',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF8B5E0A),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              colegio.nombre,
              style: GoogleFonts.merriweather(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '«${promocion.nombrePromo}»',
              style: GoogleFonts.merriweather(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: const Color(0xFFFDE6B3),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _InfoMeta(
                  icon: Icons.location_city_outlined,
                  text: colegio.ciudad,
                ),
                if (seccion?.tutorNombre != null &&
                    seccion!.tutorNombre!.isNotEmpty)
                  _InfoMeta(
                    icon: Icons.school_outlined,
                    text: seccion!.tutorNombre!,
                  ),
                if (promocion.himnoOCancion != null &&
                    promocion.himnoOCancion!.isNotEmpty)
                  _InfoMeta(
                    icon: Icons.music_note_outlined,
                    text: promocion.himnoOCancion!,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoMeta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoMeta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white.withAlpha(205)),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.white.withAlpha(225),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

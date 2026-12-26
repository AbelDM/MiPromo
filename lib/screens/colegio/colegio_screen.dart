import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';

/// Ficha detallada del Colegio + Directorio visual cronológico de Promociones.
class ColegioScreen extends StatelessWidget {
  final ValueChanged<Promocion>? onSelectPromocion;

  const ColegioScreen({super.key, this.onSelectPromocion});

  Future<void> _abrirUrl(BuildContext context, String rawUrl) async {
    final normalized =
        rawUrl.startsWith('http://') || rawUrl.startsWith('https://')
            ? rawUrl
            : 'https://$rawUrl';
    final uri = Uri.tryParse(normalized);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el enlace.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final colegio = state.colegioActual;
    final promociones = state.promocionesDelColegio;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Colegio'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: state.isBusy ? null : () => state.refreshWorkspace(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: state.refreshWorkspace,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Cabecera detallada del Colegio
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.secondary,
                              width: 1.8,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: (colegio.logoUrl != null &&
                                  colegio.logoUrl!.isNotEmpty)
                              ? Image.network(
                                  colegio.logoUrl!,
                                  fit: BoxFit.cover,
                                )
                              : const Icon(
                                  Icons.account_balance_rounded,
                                  color: AppColors.secondary,
                                  size: 30,
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      colegio.nombre,
                                      style: textTheme.headlineSmall,
                                    ),
                                  ),
                                  if (colegio.verificado)
                                    const Icon(
                                      Icons.verified_rounded,
                                      color: AppColors.secondary,
                                      size: 20,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                colegio.anioFundacion != null
                                    ? '${colegio.ciudad} · Fundado en ${colegio.anioFundacion}'
                                    : colegio.ciudad,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (colegio.descripcion != null &&
                        colegio.descripcion!.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(colegio.descripcion!, style: textTheme.bodyMedium),
                    ],
                    const SizedBox(height: 12),
                    if (colegio.direccion != null &&
                        colegio.direccion!.isNotEmpty)
                      _MetaRow(
                        icon: Icons.place_outlined,
                        text: colegio.direccion!,
                      ),
                    if (colegio.telefono != null &&
                        colegio.telefono!.isNotEmpty)
                      _MetaRow(
                        icon: Icons.phone_outlined,
                        text: colegio.telefono!,
                      ),
                    if (colegio.correoContacto != null &&
                        colegio.correoContacto!.isNotEmpty)
                      _MetaRow(
                        icon: Icons.mail_outline,
                        text: colegio.correoContacto!,
                      ),
                    if (colegio.tieneRedesSociales) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (colegio.facebookUrl?.isNotEmpty ?? false)
                            _SocialChip(
                              label: 'Facebook',
                              icon: Icons.facebook_rounded,
                              onTap: () =>
                                  _abrirUrl(context, colegio.facebookUrl!),
                            ),
                          if (colegio.instagramUrl?.isNotEmpty ?? false)
                            _SocialChip(
                              label: 'Instagram',
                              icon: Icons.camera_alt_outlined,
                              onTap: () =>
                                  _abrirUrl(context, colegio.instagramUrl!),
                            ),
                          if (colegio.tiktokUrl?.isNotEmpty ?? false)
                            _SocialChip(
                              label: 'TikTok',
                              icon: Icons.music_note_rounded,
                              onTap: () =>
                                  _abrirUrl(context, colegio.tiktokUrl!),
                            ),
                          if (colegio.youtubeUrl?.isNotEmpty ?? false)
                            _SocialChip(
                              label: 'YouTube',
                              icon: Icons.play_circle_outline_rounded,
                              onTap: () =>
                                  _abrirUrl(context, colegio.youtubeUrl!),
                            ),
                          if (colegio.webUrl?.isNotEmpty ?? false)
                            _SocialChip(
                              label: 'Sitio web',
                              icon: Icons.language_rounded,
                              onTap: () => _abrirUrl(context, colegio.webUrl!),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Directorio Visual de Promociones ordenado cronológicamente
            Row(
              children: [
                const Icon(
                  Icons.grid_view_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Promociones por Año (${promociones.length})',
                    style: textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Toca una promoción para explorar su muro público y recuerdos compartidos.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (promociones.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('Aún no hay promociones registradas.'),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.88,
                ),
                itemCount: promociones.length,
                itemBuilder: (context, index) {
                  final promo = promociones[index];
                  final esMiPromo = promo.id == state.promocionActual.id;
                  return _PromocionGridCard(
                    promocion: promo,
                    esMiPromo: esMiPromo,
                    onTap: () => onSelectPromocion?.call(promo),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _PromocionGridCard extends StatelessWidget {
  final Promocion promocion;
  final bool esMiPromo;
  final VoidCallback onTap;

  const _PromocionGridCard({
    required this.promocion,
    required this.esMiPromo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: esMiPromo ? AppColors.secondary : AppColors.divider,
          width: esMiPromo ? 1.8 : 0.8,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo de la promoción o escudo "Nostalgia Moderna"
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: esMiPromo ? AppColors.secondary : AppColors.primary,
                    width: 2,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: (promocion.logoUrl != null &&
                        promocion.logoUrl!.isNotEmpty)
                    ? Image.network(
                        promocion.logoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _escudoPlaceholder(),
                      )
                    : _escudoPlaceholder(),
              ),
              const SizedBox(height: 12),
              Text(
                promocion.nombrePromo,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.merriweather(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: esMiPromo
                      ? AppColors.secondarySoft
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  promocion.rangoAnios,
                  style: textTheme.labelMedium?.copyWith(
                    color: esMiPromo
                        ? const Color(0xFF8B5E0A)
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _escudoPlaceholder() {
    return Container(
      color: AppColors.primary,
      child: const Center(
        child: Icon(
          Icons.shield_outlined,
          size: 34,
          color: AppColors.secondary,
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _SocialChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _SocialChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 16, color: AppColors.primary),
      label: Text(label),
      onPressed: onTap,
    );
  }
}

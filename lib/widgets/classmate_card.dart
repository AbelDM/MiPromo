import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/models.dart';

class ClassmateCard extends StatefulWidget {
  final Usuario usuario;
  final bool esDelegado;
  final VoidCallback? onWhatsAppTap;

  const ClassmateCard({
    super.key,
    required this.usuario,
    required this.esDelegado,
    this.onWhatsAppTap,
  });

  @override
  State<ClassmateCard> createState() => _ClassmateCardState();
}

class _ClassmateCardState extends State<ClassmateCard> {
  bool _verFotoEscolar = false;

  @override
  Widget build(BuildContext context) {
    final user = widget.usuario;
    final textTheme = Theme.of(context).textTheme;
    final tieneFotoEscolar =
        user.fotoEscolarUrl != null && user.fotoEscolarUrl!.isNotEmpty;
    final fotoUrl = (_verFotoEscolar && tieneFotoEscolar)
        ? user.fotoEscolarUrl
        : user.fotoActualUrl;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                GestureDetector(
                  onTap: tieneFotoEscolar
                      ? () => setState(() => _verFotoEscolar = !_verFotoEscolar)
                      : null,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.surfaceVariant,
                        backgroundImage: (fotoUrl != null && fotoUrl.isNotEmpty)
                            ? NetworkImage(fotoUrl)
                            : null,
                        child: (fotoUrl == null || fotoUrl.isEmpty)
                            ? Text(
                                user.iniciales,
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                      if (tieneFotoEscolar)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: _verFotoEscolar
                                  ? AppColors.secondary
                                  : AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              _verFotoEscolar
                                  ? Icons.history_edu
                                  : Icons.swap_horiz,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (tieneFotoEscolar) ...[
                  const SizedBox(height: 4),
                  Text(
                    _verFotoEscolar ? 'Escolar' : 'Actual',
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _verFotoEscolar
                          ? const Color(0xFF9A6A10)
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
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
                          user.nombreCompleto,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      if (widget.esDelegado)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Delegado',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF8B5E0A),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (user.mostrarOcupacion &&
                      user.ocupacion != null &&
                      user.ocupacion!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Text(
                        user.ocupacion!,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  if (user.mostrarCiudad &&
                      user.ciudadActual != null &&
                      user.ciudadActual!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(user.ciudadActual!, style: textTheme.bodySmall),
                      ],
                    ),
                  ],
                  if (user.mostrarWhatsapp &&
                      user.whatsapp != null &&
                      user.whatsapp!.isNotEmpty &&
                      widget.onWhatsAppTap != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: widget.onWhatsAppTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.statusApproved,
                          side: const BorderSide(
                            color: AppColors.statusApproved,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.chat_outlined, size: 15),
                        label: const Text(
                          'WhatsApp',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

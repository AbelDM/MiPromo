import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../widgets/classmate_card.dart';

class AnuarioScreen extends StatefulWidget {
  const AnuarioScreen({super.key});

  @override
  State<AnuarioScreen> createState() => _AnuarioScreenState();
}

class _AnuarioScreenState extends State<AnuarioScreen> {
  String? _selectedSeccionId;

  Future<void> _abrirWhatsApp(
    BuildContext context, {
    String? telefono,
    required String mensaje,
  }) async {
    final encoded = Uri.encodeComponent(mensaje);
    final url = (telefono != null && telefono.isNotEmpty)
        ? Uri.parse('https://wa.me/$telefono?text=$encoded')
        : Uri.parse('https://wa.me/?text=$encoded');

    final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir WhatsApp en este dispositivo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;
    final secciones = state.secciones;
    final miSeccionId = state.miSeccion?.id ??
        (secciones.isNotEmpty ? secciones.first.id : '');
    final activeSeccionId = _selectedSeccionId ?? miSeccionId;

    Seccion? activeSeccion;
    for (final s in secciones) {
      if (s.id == activeSeccionId) {
        activeSeccion = s;
        break;
      }
    }

    final companeros = state.getCompanerosPorSeccion(activeSeccionId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anuario de la Promo'),
      ),
      body: Column(
        children: [
          // Selector rápido de secciones del mismo año
          Container(
            width: double.infinity,
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Secciones · Promo ${state.promocionActual.anioEgreso}',
                  style: textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: secciones.map((sec) {
                      final isSelected = sec.id == activeSeccionId;
                      final isMine = sec.id == miSeccionId;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            isMine
                                ? '${sec.nombreSeccion} (Mi sección)'
                                : sec.nombreSeccion,
                          ),
                          selected: isSelected,
                          onSelected: (_) =>
                              setState(() => _selectedSeccionId = sec.id),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                if (activeSeccion?.tutorNombre != null &&
                    activeSeccion!.tutorNombre!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Tutor(a): ${activeSeccion.tutorNombre}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),

          // Botón destacado "Invitar por WhatsApp"
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final texto =
                      '¡Hola! Ya tenemos nuestro Anuario Vivo en MiPromo para '
                      '${state.colegioActual.nombre} — Promo ${state.promocionActual.anioEgreso} '
                      '(${activeSeccion?.nombreSeccion ?? ""}). '
                      'Únete aquí para ver nuestras fotos y próximos reencuentros.';
                  _abrirWhatsApp(context, mensaje: texto);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.share_outlined),
                label: const Text('Invitar compañeros por WhatsApp'),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${companeros.length} exalumnos verificados',
                  style: textTheme.bodySmall,
                ),
                const Spacer(),
                Text(
                  'Toca la foto para ver versión escolar',
                  style: textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),

          // Lista de compañeros
          Expanded(
            child: companeros.isEmpty
                ? Center(
                    child: Text(
                      'Aún no hay exalumnos aprobados en esta sección.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: companeros.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final comp = companeros[index];
                      return ClassmateCard(
                        usuario: comp,
                        esDelegado: state.isUsuarioDelegadoDeSeccion(
                          comp.id,
                          activeSeccionId,
                        ),
                        onWhatsAppTap: () {
                          _abrirWhatsApp(
                            context,
                            telefono: comp.whatsapp,
                            mensaje:
                                '¡Hola ${comp.nombreCompleto.split(' ').first}! Te escribo desde MiPromo (${state.colegioActual.nombre} ${state.promocionActual.anioEgreso}).',
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

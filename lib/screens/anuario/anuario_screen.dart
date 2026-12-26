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

  Future<void> _abrirEnlace(BuildContext context, String rawUrl) async {
    final normalized =
        rawUrl.startsWith('http://') || rawUrl.startsWith('https://')
            ? rawUrl
            : 'https://$rawUrl';
    final uri = Uri.tryParse(normalized);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir WhatsApp en este dispositivo.'),
        ),
      );
    }
  }

  Future<void> _abrirWhatsApp(
    BuildContext context, {
    String? telefono,
    required String mensaje,
  }) async {
    final encoded = Uri.encodeComponent(mensaje);
    final url = (telefono != null && telefono.isNotEmpty)
        ? 'https://wa.me/$telefono?text=$encoded'
        : 'https://wa.me/?text=$encoded';
    await _abrirEnlace(context, url);
  }

  /// Selector escalable en cuadrícula compacta + buscador para promociones con 16+ secciones.
  Future<void> _abrirSelectorSecciones(
    BuildContext context,
    List<Seccion> secciones,
    String activeId,
    String miSeccionId,
  ) async {
    var query = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filtradas = secciones
                .where(
                  (s) => s.nombreSeccion
                      .toLowerCase()
                      .contains(query.trim().toLowerCase()),
                )
                .toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.65,
              maxChildSize: 0.9,
              builder: (_, scrollCtrl) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Todas las secciones (${secciones.length})',
                        style: Theme.of(ctx).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        onChanged: (v) => setSheetState(() => query = v),
                        decoration: const InputDecoration(
                          hintText: 'Buscar sección (ej. A, P, 12...)',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: GridView.builder(
                          controller: scrollCtrl,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 2.1,
                          ),
                          itemCount: filtradas.length,
                          itemBuilder: (_, index) {
                            final sec = filtradas[index];
                            final selected = sec.id == activeId;
                            final isMine = sec.id == miSeccionId;
                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                setState(() => _selectedSeccionId = sec.id);
                                Navigator.of(ctx).pop();
                              },
                              child: Container(
                                alignment: Alignment.center,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primary
                                      : (isMine
                                          ? AppColors.secondarySoft
                                          : AppColors.surface),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primary
                                        : AppColors.divider,
                                  ),
                                ),
                                child: Text(
                                  sec.nombreSeccion,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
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
    final puedeVerGrupoWhatsApp = state.esMiSeccionAprobada(activeSeccionId) &&
        (activeSeccion?.whatsappGroupUrl?.isNotEmpty ?? false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anuario de la Promo'),
      ),
      body: Column(
        children: [
          // Selector escalable de secciones (soporta 16+ sin saturar)
          Container(
            width: double.infinity,
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Secciones · ${state.promocionActual.rangoAnios}',
                        style: textTheme.labelMedium,
                      ),
                    ),
                    if (secciones.length > 4)
                      TextButton.icon(
                        onPressed: () => _abrirSelectorSecciones(
                          context,
                          secciones,
                          activeSeccionId,
                          miSeccionId,
                        ),
                        icon: const Icon(Icons.apps_rounded, size: 16),
                        label: Text('Ver todas (${secciones.length})'),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: secciones.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final sec = secciones[index];
                      final isSelected = sec.id == activeSeccionId;
                      final isMine = sec.id == miSeccionId;
                      return ChoiceChip(
                        label: Text(
                          isMine
                              ? '${sec.nombreSeccion} ★'
                              : sec.nombreSeccion,
                        ),
                        selected: isSelected,
                        onSelected: (_) =>
                            setState(() => _selectedSeccionId = sec.id),
                      );
                    },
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

          // Grupo de WhatsApp privado (visible SOLO para miembros aprobados de su propia sección)
          if (puedeVerGrupoWhatsApp)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _abrirEnlace(context, activeSeccion!.whatsappGroupUrl!),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.statusApproved,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.groups_2_outlined),
                  label: Text(
                    'Unirme al grupo de WhatsApp (${activeSeccion!.nombreSeccion})',
                  ),
                ),
              ),
            ),

          // Botón "Invitar compañeros por WhatsApp"
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final texto =
                      '¡Hola! Ya tenemos nuestro Anuario Vivo en MiPromo para '
                      '${state.colegioActual.nombre} — Promo ${state.promocionActual.rangoAnios} '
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

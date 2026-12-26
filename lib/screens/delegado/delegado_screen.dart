import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/app_state.dart';

/// Panel básico de Delegado — visible únicamente para usuarios con rol `delegado`.
class DelegadoScreen extends StatefulWidget {
  const DelegadoScreen({super.key});

  @override
  State<DelegadoScreen> createState() => _DelegadoScreenState();
}

class _DelegadoScreenState extends State<DelegadoScreen> {
  late TextEditingController _nombrePromoCtrl;
  late TextEditingController _anioInicioCtrl;
  late TextEditingController _tutorCtrl;
  late TextEditingController _cancionCtrl;
  late TextEditingController _whatsappGrupoCtrl;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nombrePromoCtrl = TextEditingController();
    _anioInicioCtrl = TextEditingController();
    _tutorCtrl = TextEditingController();
    _cancionCtrl = TextEditingController();
    _whatsappGrupoCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nombrePromoCtrl.dispose();
    _anioInicioCtrl.dispose();
    _tutorCtrl.dispose();
    _cancionCtrl.dispose();
    _whatsappGrupoCtrl.dispose();
    super.dispose();
  }

  void _syncOnce(AppState state) {
    if (_initialized) return;
    _initialized = true;
    _nombrePromoCtrl.text = state.promocionActual.nombrePromo;
    _anioInicioCtrl.text = state.promocionActual.anioInicio?.toString() ?? '';
    _tutorCtrl.text = state.miSeccion?.tutorNombre ?? '';
    _cancionCtrl.text = state.promocionActual.himnoOCancion ?? '';
    _whatsappGrupoCtrl.text = state.miSeccion?.whatsappGroupUrl ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    _syncOnce(state);
    final textTheme = Theme.of(context).textTheme;
    final pendientes = state.solicitudesPendientes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Delegado'),
        actions: [
          IconButton(
            tooltip: 'Actualizar solicitudes',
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
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.secondarySoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.secondary.withAlpha(110)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_rounded,
                    color: Color(0xFF8B5E0A),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Eres Delegado de ${state.miSeccion?.nombreSeccion ?? "tu sección"}. '
                      'Solo aprueba a compañeros que reconozcas para mantener la promoción segura.',
                      style: textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF6A4707),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Solicitudes pendientes
            Row(
              children: [
                Text('Solicitudes pendientes', style: textTheme.headlineSmall),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.statusPendingBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${pendientes.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.statusPending,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (pendientes.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: AppColors.statusApproved,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No tienes solicitudes pendientes por revisar.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...pendientes.map((sol) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppColors.surfaceVariant,
                                child: Text(
                                  sol.iniciales,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      sol.nombreCompleto,
                                      style: textTheme.titleMedium,
                                    ),
                                    Text(sol.correo, style: textTheme.bodySmall),
                                    if (sol.ciudadActual != null)
                                      Text(
                                        sol.ciudadActual!,
                                        style: textTheme.bodySmall,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: state.isBusy
                                      ? null
                                      : () async {
                                          final ok =
                                              await state.resolverSolicitud(
                                            sol.id,
                                            aprobar: true,
                                          );
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                ok
                                                    ? '${sol.nombreCompleto} fue aprobado(a) en el anuario.'
                                                    : (state.errorMessage ??
                                                        'Error al aprobar.'),
                                              ),
                                            ),
                                          );
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.statusApproved,
                                    foregroundColor: Colors.white,
                                  ),
                                  icon:
                                      const Icon(Icons.check_rounded, size: 18),
                                  label: const Text('Aprobar'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: state.isBusy
                                      ? null
                                      : () async {
                                          final ok =
                                              await state.resolverSolicitud(
                                            sol.id,
                                            aprobar: false,
                                          );
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                ok
                                                    ? 'Solicitud de ${sol.nombreCompleto} rechazada.'
                                                    : (state.errorMessage ??
                                                        'Error al rechazar.'),
                                              ),
                                            ),
                                          );
                                        },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.statusDeclined,
                                    side: const BorderSide(
                                      color: AppColors.statusDeclined,
                                    ),
                                  ),
                                  icon:
                                      const Icon(Icons.close_rounded, size: 18),
                                  label: const Text('Rechazar'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

            const SizedBox(height: 22),

            // Edición básica de datos de la promoción y sección
            Text(
              'Datos de la Promoción y Sección',
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _nombrePromoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la promoción',
                        prefixIcon: Icon(Icons.workspace_premium_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _anioInicioCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Año de inicio (para rango ej. 2003 - 2007)',
                        prefixIcon: Icon(Icons.history_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _tutorCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Profesor(a) tutor(a) de la sección',
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _cancionCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Himno o canción del año',
                        prefixIcon: Icon(Icons.music_note_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _whatsappGrupoCtrl,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Enlace al grupo de WhatsApp de la sección',
                        hintText: 'https://chat.whatsapp.com/...',
                        prefixIcon: Icon(Icons.groups_2_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: state.isBusy
                          ? null
                          : () async {
                              final ok =
                                  await state.actualizarDatosPromocionYSeccion(
                                nombrePromo: _nombrePromoCtrl.text,
                                himnoOCancion: _cancionCtrl.text,
                                anioInicio:
                                    int.tryParse(_anioInicioCtrl.text.trim()),
                                tutorNombre: _tutorCtrl.text,
                                whatsappGroupUrl: _whatsappGrupoCtrl.text,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'Datos de la promoción y sección actualizados.'
                                        : (state.errorMessage ??
                                            'Error al guardar datos.'),
                                  ),
                                ),
                              );
                            },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Guardar datos de la promo'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

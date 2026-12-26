import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/memory_card.dart';
import '../../widgets/promo_header_card.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenGaleria;
  final VoidCallback onOpenColegio;
  final VoidCallback onOpenDelegado;
  final VoidCallback onOpenAdmin;

  const HomeScreen({
    super.key,
    required this.onOpenGaleria,
    required this.onOpenColegio,
    required this.onOpenDelegado,
    required this.onOpenAdmin,
  });

  Future<void> _abrirCrearEvento(BuildContext context) async {
    final tituloCtrl = TextEditingController();
    final lugarCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var fechaSeleccionada = DateTime.now().add(const Duration(days: 14));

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
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Proponer Reencuentro',
                      style: Theme.of(ctx).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: tituloCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Título del reencuentro',
                        hintText: 'Ej. Almuerzo de la Promo',
                        prefixIcon: Icon(Icons.celebration_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: lugarCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Lugar',
                        hintText: 'Ej. Miraflores, Lima',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: fechaSeleccionada,
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 730)),
                        );
                        if (picked != null) {
                          setSheetState(() => fechaSeleccionada = picked);
                        }
                      },
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(
                        'Fecha: ${fechaSeleccionada.day}/${fechaSeleccionada.month}/${fechaSeleccionada.year}',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Descripción breve',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (tituloCtrl.text.trim().isEmpty ||
                            lugarCtrl.text.trim().isEmpty) {
                          return;
                        }
                        final state = context.read<AppState>();
                        final ok = await state.crearEvento(
                          titulo: tituloCtrl.text,
                          fecha: fechaSeleccionada,
                          lugar: lugarCtrl.text,
                          descripcion: descCtrl.text,
                        );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Reencuentro publicado para tu promoción.'
                                    : (state.errorMessage ??
                                        'No se pudo crear el evento.'),
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Publicar reencuentro'),
                    ),
                  ],
                ),
              ),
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
    final ultimasFotos = state.recuerdos.take(4).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('MiPromo'),
        actions: [
          if (state.esDelegado)
            IconButton(
              tooltip: 'Panel de Delegado',
              icon: Badge(
                isLabelVisible: state.solicitudesPendientes.isNotEmpty,
                backgroundColor: AppColors.secondary,
                label: Text('${state.solicitudesPendientes.length}'),
                child: const Icon(Icons.verified_user_outlined),
              ),
              onPressed: onOpenDelegado,
            ),
          if (state.esAdmin)
            IconButton(
              tooltip: 'Panel Admin',
              icon: const Icon(Icons.admin_panel_settings_outlined),
              onPressed: onOpenAdmin,
            ),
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
            GestureDetector(
              onTap: onOpenColegio,
              child: PromoHeaderCard(
                colegio: state.colegioActual,
                promocion: state.promocionActual,
                seccion: state.miSeccion,
                esDelegado: state.esDelegado,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onOpenColegio,
              icon: const Icon(Icons.account_balance_outlined, size: 18),
              label: const Text(
                'Ver ficha del Colegio y todas las Promociones',
              ),
            ),
            const SizedBox(height: 20),

            // Próximos Reencuentros
            Row(
              children: [
                const Icon(
                  Icons.celebration_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Próximos Reencuentros',
                    style: textTheme.headlineSmall,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _abrirCrearEvento(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nuevo'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (state.eventos.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    'Aún no hay reencuentros programados. Toca "Nuevo" para proponer la próxima reunión de tu promo.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              )
            else
              ...state.eventos.map((evento) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: EventCard(
                    evento: evento,
                    miEstado: state.getMiAsistencia(evento.id),
                    countVoy: state.countAsistencia(
                      evento.id,
                      EstadoAsistencia.voy,
                    ),
                    countTalVez: state.countAsistencia(
                      evento.id,
                      EstadoAsistencia.talVez,
                    ),
                    countNoPuedo: state.countAsistencia(
                      evento.id,
                      EstadoAsistencia.noPuedo,
                    ),
                    onSelectEstado: (estado) {
                      state.setAsistencia(evento.id, estado);
                    },
                  ),
                );
              }),
            const SizedBox(height: 12),

            // Vista previa de las últimas fotos subidas al álbum
            Row(
              children: [
                const Icon(
                  Icons.photo_album_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child:
                      Text('Últimos Recuerdos', style: textTheme.headlineSmall),
                ),
                TextButton(
                  onPressed: onOpenGaleria,
                  child: const Text('Ver álbum'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (ultimasFotos.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    'El álbum de tu promoción está esperando su primera foto escolar o de reencuentro.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: 210,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ultimasFotos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    return SizedBox(
                      width: 175,
                      child: MemoryCard(
                        recuerdo: ultimasFotos[index],
                        onTap: onOpenGaleria,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

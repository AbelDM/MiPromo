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

  const HomeScreen({super.key, required this.onOpenGaleria});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;
    final ultimasFotos = state.recuerdos.take(4).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('MiPromo'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      'Privado',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          PromoHeaderCard(
            colegio: state.colegioActual,
            promocion: state.promocionActual,
            seccion: state.miSeccion,
            esDelegado: state.esDelegado,
          ),
          const SizedBox(height: 22),

          // Próximos Reencuentros
          Row(
            children: [
              const Icon(
                Icons.celebration_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text('Próximos Reencuentros', style: textTheme.headlineSmall),
            ],
          ),
          const SizedBox(height: 12),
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
                child: Text('Últimos Recuerdos', style: textTheme.headlineSmall),
              ),
              TextButton(
                onPressed: onOpenGaleria,
                child: const Text('Ver álbum'),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
    );
  }
}

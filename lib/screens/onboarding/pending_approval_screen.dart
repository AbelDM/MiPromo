import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/app_state.dart';

class PendingApprovalScreen extends StatelessWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;
    final rechazado = state.isRejected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificación comunitaria'),
        actions: [
          TextButton(
            onPressed: () => state.logout(),
            child: const Text(
              'Cerrar sesión',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: rechazado
                              ? AppColors.statusDeclinedBg
                              : AppColors.statusPendingBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          rechazado
                              ? Icons.block_rounded
                              : Icons.hourglass_top_rounded,
                          size: 40,
                          color: rechazado
                              ? AppColors.statusDeclined
                              : AppColors.statusPending,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        rechazado
                            ? 'Solicitud no aprobada'
                            : 'Solicitud en revisión',
                        style: textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        rechazado
                            ? 'El Delegado de la sección no pudo confirmar tu ingreso. Si crees que es un error, comunícate con un compañero de tu promoción.'
                            : 'Para cuidar la privacidad de ${state.colegioActual.nombre} (${state.promocionActual.anioEgreso}), un Delegado de ${state.miSeccion?.nombreSeccion ?? "tu sección"} debe confirmar que perteneces a la promoción.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (!rechazado)
                        ElevatedButton.icon(
                          onPressed: state.isBusy
                              ? null
                              : () => state.refreshWorkspace(),
                          icon: state.isBusy
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded),
                          label: const Text('Comprobar aprobación'),
                        ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => state.logout(),
                        child: const Text('Cerrar sesión'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

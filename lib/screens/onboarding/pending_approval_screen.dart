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
                        decoration: const BoxDecoration(
                          color: AppColors.statusPendingBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.hourglass_top_rounded,
                          size: 40,
                          color: AppColors.statusPending,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Solicitud en revisión',
                        style: textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Para cuidar la privacidad de ${state.colegioActual.nombre} (${state.promocionActual.anioEgreso}), un Delegado de ${state.miSeccion?.nombreSeccion ?? "tu sección"} debe confirmar que perteneces a la promoción.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () =>
                            state.simulateDelegadoApprovalForCurrentUser(),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Simular aprobación (Demo)'),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => state.logout(),
                        child: const Text('Volver al inicio'),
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

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';

/// Panel global de Administración — visible únicamente para usuarios con `es_admin = true`.
class AdminScreen extends StatelessWidget {
  final bool isStandalone;

  const AdminScreen({super.key, this.isStandalone = false});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;
    final colegios = state.adminColegios;
    final promos = state.adminPromociones;
    final usuarios = state.adminUsuarios;
    final pendientes = state.adminSolicitudesPendientes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Admin · MiPromo'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: state.isBusy ? null : () => state.refreshWorkspace(),
          ),
          if (isStandalone)
            IconButton(
              tooltip: 'Cerrar sesión',
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => state.logout(),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: state.refreshWorkspace,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Banner de administrador
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: AppColors.secondary,
                    size: 34,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.usuarioActual?.nombreCompleto ??
                              'Administrador',
                          style: textTheme.titleMedium
                              ?.copyWith(color: Colors.white),
                        ),
                        Text(
                          state.usuarioActual?.correo ?? '',
                          style: textTheme.bodySmall
                              ?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Resumen global
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Colegios',
                    value: '${colegios.length}',
                    icon: Icons.school_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Promos',
                    value: '${promos.length}',
                    icon: Icons.workspace_premium_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Usuarios',
                    value: '${usuarios.length}',
                    icon: Icons.people_outline,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Pendientes',
                    value: '${pendientes.length}',
                    icon: Icons.hourglass_top_rounded,
                    highlight: pendientes.isNotEmpty,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Solicitudes pendientes globales
            Text('Solicitudes pendientes', style: textTheme.headlineSmall),
            const SizedBox(height: 10),
            if (pendientes.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No hay solicitudes pendientes en la plataforma.'),
                ),
              )
            else
              ...pendientes.map((u) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.nombreCompleto, style: textTheme.titleMedium),
                          Text(u.correo, style: textTheme.bodySmall),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: state.isBusy
                                      ? null
                                      : () => state.resolverSolicitud(
                                            u.id,
                                            aprobar: true,
                                          ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.statusApproved,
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
                                      : () => state.resolverSolicitud(
                                            u.id,
                                            aprobar: false,
                                          ),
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

            // Colegios registrados
            Text('Colegios registrados', style: textTheme.headlineSmall),
            const SizedBox(height: 10),
            if (colegios.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Aún no hay colegios registrados.'),
                ),
              )
            else
              Card(
                child: Column(
                  children: colegios.map((c) {
                    return SwitchListTile(
                      title: Text(c.nombre),
                      subtitle: Text(
                        '${c.ciudad} · ${c.verificado ? "Verificado" : "Sin verificar"}',
                      ),
                      value: c.verificado,
                      onChanged: state.isBusy
                          ? null
                          : (v) => state.toggleVerificarColegio(
                                c.id,
                                verificado: v,
                              ),
                    );
                  }).toList(),
                ),
              ),
            const SizedBox(height: 22),

            // Usuarios registrados
            Text('Usuarios (${usuarios.length})', style: textTheme.headlineSmall),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: usuarios.map((u) {
                  final estadoColor = switch (u.estadoVerificacion) {
                    EstadoVerificacion.aprobado => AppColors.statusApproved,
                    EstadoVerificacion.pendiente => AppColors.statusPending,
                    EstadoVerificacion.rechazado => AppColors.statusDeclined,
                  };
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.surfaceVariant,
                      child: Text(
                        u.iniciales,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(child: Text(u.nombreCompleto)),
                        if (u.esAdmin)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'ADMIN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF8B5E0A),
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Text(u.correo),
                    trailing: Text(
                      u.estadoVerificacion.name,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: estadoColor,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: highlight ? AppColors.statusPendingBg : AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(
              icon,
              color: highlight ? AppColors.statusPending : AppColors.primary,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

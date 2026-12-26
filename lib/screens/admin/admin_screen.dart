import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';

/// Panel global de Administración — visible únicamente para usuarios con `rol_global = 'admin'`.
/// Permite crear y editar colegios con ficha detallada + redes sociales,
/// verificar colegios y aprobar/rechazar solicitudes globales.
class AdminScreen extends StatelessWidget {
  final bool isStandalone;

  const AdminScreen({super.key, this.isStandalone = false});

  Future<void> _abrirFormularioColegio(
    BuildContext context, {
    Colegio? existente,
  }) async {
    final esNuevo = existente == null;
    final nombreCtrl = TextEditingController(text: existente?.nombre ?? '');
    final ciudadCtrl = TextEditingController(
      text: existente?.ciudad ?? 'Lima, Perú',
    );
    final direccionCtrl =
        TextEditingController(text: existente?.direccion ?? '');
    final anioCtrl = TextEditingController(
      text: existente?.anioFundacion?.toString() ?? '',
    );
    final descCtrl = TextEditingController(text: existente?.descripcion ?? '');
    final telCtrl = TextEditingController(text: existente?.telefono ?? '');
    final correoCtrl =
        TextEditingController(text: existente?.correoContacto ?? '');
    final fbCtrl = TextEditingController(text: existente?.facebookUrl ?? '');
    final igCtrl = TextEditingController(text: existente?.instagramUrl ?? '');
    final tkCtrl = TextEditingController(text: existente?.tiktokUrl ?? '');
    final ytCtrl = TextEditingController(text: existente?.youtubeUrl ?? '');
    final webCtrl = TextEditingController(text: existente?.webUrl ?? '');
    var verificado = existente?.verificado ?? true;
    var guardando = false;

    String? nullIfEmpty(String value) {
      final t = value.trim();
      return t.isEmpty ? null : t;
    }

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
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.85,
              maxChildSize: 0.95,
              builder: (_, scrollCtrl) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    18,
                    20,
                    MediaQuery.of(ctx).viewInsets.bottom + 24,
                  ),
                  child: ListView(
                    controller: scrollCtrl,
                    children: [
                      Text(
                        esNuevo ? 'Nuevo Colegio' : 'Editar Colegio',
                        style: Theme.of(ctx).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: nombreCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del colegio *',
                          prefixIcon: Icon(Icons.school_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: ciudadCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Ciudad *',
                          prefixIcon: Icon(Icons.location_city_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: direccionCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Dirección institucional',
                          prefixIcon: Icon(Icons.place_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: anioCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Año de fundación (ej. 1950)',
                          prefixIcon: Icon(Icons.history_edu_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: descCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Historia / reseña institucional',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: telCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono institucional',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: correoCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Correo de contacto',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Redes sociales (opcional)',
                        style: Theme.of(ctx).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: fbCtrl,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Facebook URL',
                          prefixIcon: Icon(Icons.facebook_rounded),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: igCtrl,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Instagram URL',
                          prefixIcon: Icon(Icons.camera_alt_outlined),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: tkCtrl,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'TikTok URL',
                          prefixIcon: Icon(Icons.music_note_rounded),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: ytCtrl,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'YouTube URL',
                          prefixIcon: Icon(Icons.play_circle_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: webCtrl,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Sitio Web oficial',
                          prefixIcon: Icon(Icons.language_rounded),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Colegio verificado'),
                        value: verificado,
                        onChanged: (v) => setSheetState(() => verificado = v),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: guardando
                            ? null
                            : () async {
                                if (nombreCtrl.text.trim().isEmpty ||
                                    ciudadCtrl.text.trim().isEmpty) {
                                  return;
                                }
                                setSheetState(() => guardando = true);
                                final model = Colegio(
                                  id: existente?.id ?? '',
                                  nombre: nombreCtrl.text.trim(),
                                  ciudad: ciudadCtrl.text.trim(),
                                  logoUrl: existente?.logoUrl,
                                  verificado: verificado,
                                  descripcion: nullIfEmpty(descCtrl.text),
                                  direccion: nullIfEmpty(direccionCtrl.text),
                                  anioFundacion:
                                      int.tryParse(anioCtrl.text.trim()),
                                  telefono: nullIfEmpty(telCtrl.text),
                                  correoContacto: nullIfEmpty(correoCtrl.text),
                                  facebookUrl: nullIfEmpty(fbCtrl.text),
                                  instagramUrl: nullIfEmpty(igCtrl.text),
                                  tiktokUrl: nullIfEmpty(tkCtrl.text),
                                  youtubeUrl: nullIfEmpty(ytCtrl.text),
                                  webUrl: nullIfEmpty(webCtrl.text),
                                );
                                final state = context.read<AppState>();
                                final ok = await state.guardarColegioAdmin(
                                  model,
                                  esNuevo: esNuevo,
                                );
                                if (!ctx.mounted) return;
                                if (ok) {
                                  Navigator.of(ctx).pop();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          esNuevo
                                              ? 'Colegio creado correctamente.'
                                              : 'Colegio actualizado.',
                                        ),
                                      ),
                                    );
                                  }
                                } else {
                                  setSheetState(() => guardando = false);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          state.errorMessage ??
                                              'Error al guardar el colegio.',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                        icon: guardando
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          esNuevo ? 'Crear colegio' : 'Guardar cambios',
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormularioColegio(context),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_business_outlined),
        label: const Text('Nuevo colegio'),
      ),
      body: RefreshIndicator(
        onRefresh: state.refreshWorkspace,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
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

            // Colegios registrados (crear, editar, verificar)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Gestión de Colegios (${colegios.length})',
                    style: textTheme.headlineSmall,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _abrirFormularioColegio(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Crear'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (colegios.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Aún no hay colegios registrados. Toca "Nuevo colegio" para crear el primero.',
                  ),
                ),
              )
            else
              ...colegios.map((c) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: Icon(
                        c.verificado
                            ? Icons.verified_rounded
                            : Icons.school_outlined,
                        color: c.verificado
                            ? AppColors.secondary
                            : AppColors.primary,
                      ),
                      title: Text(c.nombre),
                      subtitle: Text(
                        '${c.ciudad}${c.anioFundacion != null ? " · Fund. ${c.anioFundacion}" : ""}',
                      ),
                      trailing: IconButton(
                        tooltip: 'Editar colegio',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _abrirFormularioColegio(
                          context,
                          existente: c,
                        ),
                      ),
                      onTap: () => _abrirFormularioColegio(
                        context,
                        existente: c,
                      ),
                    ),
                  ),
                );
              }),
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

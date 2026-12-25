import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../services/app_state.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late TextEditingController _nombreCtrl;
  late TextEditingController _ocupacionCtrl;
  late TextEditingController _ciudadCtrl;
  late TextEditingController _whatsappCtrl;
  String? _loadedUserId;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController();
    _ocupacionCtrl = TextEditingController();
    _ciudadCtrl = TextEditingController();
    _whatsappCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _ocupacionCtrl.dispose();
    _ciudadCtrl.dispose();
    _whatsappCtrl.dispose();
    super.dispose();
  }

  void _syncControllers(AppState state) {
    final user = state.usuarioActual;
    if (user == null || _loadedUserId == user.id) return;
    _loadedUserId = user.id;
    _nombreCtrl.text = user.nombreCompleto;
    _ocupacionCtrl.text = user.ocupacion ?? '';
    _ciudadCtrl.text = user.ciudadActual ?? '';
    _whatsappCtrl.text = user.whatsapp ?? '';
  }

  Future<void> _cambiarFoto({required bool esFotoEscolar}) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;

    final state = context.read<AppState>();
    final ok = await state.subirFotoPerfil(
      file: File(picked.path),
      esFotoEscolar: esFotoEscolar,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? (esFotoEscolar
                  ? 'Foto escolar actualizada.'
                  : 'Foto actual actualizada.')
              : (state.errorMessage ?? 'No se pudo subir la foto.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    _syncControllers(state);
    final user = state.usuarioActual;
    final textTheme = Theme.of(context).textTheme;

    if (user == null) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil y Privacidad'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => state.logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          // Fotos actual y escolar (tocar para comprimir y subir a `fotos_perfil`)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _AvatarSlot(
                        label: 'Foto actual',
                        imageUrl: user.fotoActualUrl,
                        initials: user.iniciales,
                        onTap: state.isBusy
                            ? null
                            : () => _cambiarFoto(esFotoEscolar: false),
                      ),
                      const SizedBox(width: 16),
                      _AvatarSlot(
                        label: 'Foto escolar',
                        imageUrl: user.fotoEscolarUrl,
                        initials: '🎓',
                        isSecondary: true,
                        onTap: state.isBusy
                            ? null
                            : () => _cambiarFoto(esFotoEscolar: true),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.nombreCompleto,
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(user.correo, style: textTheme.bodySmall),
                            const SizedBox(height: 6),
                            Text(
                              '${state.miSeccion?.nombreSeccion ?? ""} · Promo ${state.promocionActual.anioEgreso}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Toca cualquiera de las dos fotos para subir una imagen desde tu celular (se comprime automáticamente).',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Controles de Privacidad
          Text('Control de Privacidad', style: textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Tú decides exactamente qué ven tus compañeros en el anuario. Nunca compartimos tu ubicación en tiempo real.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Mostrar mi ocupación'),
                  subtitle: const Text(
                    'Visible como etiqueta opcional en tu tarjeta del anuario.',
                  ),
                  value: user.mostrarOcupacion,
                  onChanged: (v) => state.togglePrivacidad(mostrarOcupacion: v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Mostrar mi ciudad actual'),
                  subtitle: const Text('Solo ciudad y país, nunca dirección.'),
                  value: user.mostrarCiudad,
                  onChanged: (v) => state.togglePrivacidad(mostrarCiudad: v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text(
                    'Permitir que mis compañeros vean mi botón de WhatsApp',
                  ),
                  subtitle: const Text(
                    'Desactivado por defecto para proteger tu número.',
                  ),
                  value: user.mostrarWhatsapp,
                  onChanged: (v) => state.togglePrivacidad(mostrarWhatsapp: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Edición de datos personales
          Text('Mis Datos', style: textTheme.headlineSmall),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ocupacionCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Ocupación / oficio (opcional)',
                      prefixIcon: Icon(Icons.work_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ciudadCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Ciudad actual (solo ciudad)',
                      hintText: 'Ej. Lima, Perú',
                      prefixIcon: Icon(Icons.location_city_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _whatsappCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'WhatsApp con código de país (opcional)',
                      hintText: 'Ej. 51994447715',
                      prefixIcon: Icon(Icons.chat_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: state.isBusy
                        ? null
                        : () async {
                            final ok = await state.actualizarPerfil(
                              nombreCompleto: _nombreCtrl.text,
                              ocupacion: _ocupacionCtrl.text,
                              ciudadActual: _ciudadCtrl.text,
                              whatsapp: _whatsappCtrl.text,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'Perfil actualizado correctamente.'
                                      : (state.errorMessage ??
                                          'No se pudo guardar los cambios.'),
                                ),
                              ),
                            );
                          },
                    icon: state.isBusy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Guardar cambios'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              '${AppConstants.appName} · Creado por ${AppConstants.authorName}\nSoporte: ${AppConstants.supportWhatsApp}',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarSlot extends StatelessWidget {
  final String label;
  final String? imageUrl;
  final String initials;
  final bool isSecondary;
  final VoidCallback? onTap;

  const _AvatarSlot({
    required this.label,
    required this.imageUrl,
    required this.initials,
    this.isSecondary = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: isSecondary
                    ? AppColors.secondarySoft
                    : AppColors.surfaceVariant,
                backgroundImage: (imageUrl != null && imageUrl!.isNotEmpty)
                    ? NetworkImage(imageUrl!)
                    : null,
                child: (imageUrl == null || imageUrl!.isEmpty)
                    ? Text(
                        initials,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      )
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    size: 11,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}

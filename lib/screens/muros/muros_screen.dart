import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';

/// Sistema de Muros en 3 niveles (Red Social Controlada sin algoritmos):
/// 1. Mi Sección (privado solo para miembros aprobados)
/// 2. Colegio (muro general público de todas las promociones)
/// 3. Otras Promos (exploración interna de muros de otras promociones)
class MurosScreen extends StatefulWidget {
  final int initialTab;
  final String? initialPromocionId;

  const MurosScreen({
    super.key,
    this.initialTab = 0,
    this.initialPromocionId,
  });

  @override
  State<MurosScreen> createState() => _MurosScreenState();
}

class _MurosScreenState extends State<MurosScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _promoExploradaId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 2),
    );
    _promoExploradaId = widget.initialPromocionId;
  }

  @override
  void didUpdateWidget(covariant MurosScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPromocionId != null &&
        widget.initialPromocionId != oldWidget.initialPromocionId) {
      _promoExploradaId = widget.initialPromocionId;
      _tabController.animateTo(2);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  AlcancePublicacion get _alcanceActivo {
    switch (_tabController.index) {
      case 0:
        return AlcancePublicacion.seccion;
      case 1:
        return AlcancePublicacion.colegio;
      default:
        return AlcancePublicacion.promocion;
    }
  }

  Future<void> _abrirCompositor(BuildContext context) async {
    final state = context.read<AppState>();
    final alcance = _alcanceActivo;
    final puedeAnunciar = state.esDelegado || state.esAdmin;
    final contenidoCtrl = TextEditingController();
    File? imagen;
    var comoAnuncio = false;
    var replicarColegio = false;
    var enviando = false;

    final tituloAlcance = switch (alcance) {
      AlcancePublicacion.seccion =>
        'Publicar en ${state.miSeccion?.nombreSeccion ?? "Mi Sección"} (Privado)',
      AlcancePublicacion.colegio =>
        'Publicar en Muro del Colegio',
      AlcancePublicacion.promocion =>
        'Publicar en Promo ${state.promocionActual.rangoAnios}',
    };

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
                      tituloAlcance,
                      style: Theme.of(ctx).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: contenidoCtrl,
                      enabled: !enviando,
                      maxLines: 4,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        hintText:
                            'Comparte una noticia, recuerdo o mensaje con tus compañeros...',
                      ),
                    ),
                    if (imagen != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.file(imagen!, fit: BoxFit.cover),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: enviando
                          ? null
                          : () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(
                                source: ImageSource.gallery,
                              );
                              if (picked != null) {
                                setSheetState(() => imagen = File(picked.path));
                              }
                            },
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(
                        imagen != null
                            ? 'Cambiar foto adjunta'
                            : 'Adjuntar foto (opcional)',
                      ),
                    ),
                    if (puedeAnunciar) ...[
                      const SizedBox(height: 10),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Anuncio Oficial del Delegado'),
                        subtitle: const Text(
                          'Se fijará destacado en la parte superior del muro.',
                        ),
                        value: comoAnuncio,
                        onChanged: enviando
                            ? null
                            : (v) => setSheetState(() => comoAnuncio = v),
                      ),
                      if (comoAnuncio && alcance == AlcancePublicacion.seccion)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Publicar también en el Muro General del Colegio',
                          ),
                          value: replicarColegio,
                          onChanged: enviando
                              ? null
                              : (v) => setSheetState(
                                    () => replicarColegio = v ?? false,
                                  ),
                        ),
                    ],
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: enviando
                          ? null
                          : () async {
                              if (contenidoCtrl.text.trim().isEmpty) return;
                              setSheetState(() => enviando = true);
                              final ok = await state.crearPublicacion(
                                alcance: alcance,
                                contenido: contenidoCtrl.text,
                                promocionIdOverride:
                                    alcance == AlcancePublicacion.promocion
                                        ? (_promoExploradaId ??
                                            state.promocionActual.id)
                                        : null,
                                comoAnuncioOficial: comoAnuncio,
                                replicarEnMuroColegio: replicarColegio,
                                imagenFile: imagen,
                              );
                              if (!ctx.mounted) return;
                              if (ok) {
                                Navigator.of(ctx).pop();
                              } else {
                                setSheetState(() => enviando = false);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        state.errorMessage ??
                                            'No se pudo publicar.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                      icon: enviando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded),
                      label: Text(
                        enviando
                            ? 'Publicando...'
                            : (comoAnuncio
                                ? 'Publicar Anuncio Oficial'
                                : 'Publicar'),
                      ),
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
    final promos = state.promocionesDelColegio;
    final activePromoId = _promoExploradaId ?? state.promocionActual.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Muros de la Comunidad'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.secondary,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Mi Sección'),
            Tab(text: 'Colegio'),
            Tab(text: 'Promociones'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirCompositor(context),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Publicar'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Muro Privado de Mi Sección
          _WallList(
            headerNote:
                'Espacio privado de ${state.miSeccion?.nombreSeccion ?? "tu sección"}. Solo miembros aprobados pueden leer y publicar aquí.',
            publicaciones: state.getPublicacionesMiSeccion(),
            onRefresh: state.refreshWorkspace,
          ),

          // 2. Muro General del Colegio
          _WallList(
            headerNote:
                'Muro general de ${state.colegioActual.nombre}: noticias, eventos y anuncios de todas las promociones.',
            publicaciones: state.getPublicacionesColegio(),
            onRefresh: state.refreshWorkspace,
          ),

          // 3. Muro de Otras Promociones (Exploración interna)
          Column(
            children: [
              if (promos.isNotEmpty)
                Container(
                  width: double.infinity,
                  color: AppColors.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: promos.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final p = promos[idx];
                        final selected = p.id == activePromoId;
                        return ChoiceChip(
                          label: Text('${p.rangoAnios} · ${p.nombrePromo}'),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _promoExploradaId = p.id),
                        );
                      },
                    ),
                  ),
                ),
              const Divider(height: 1),
              Expanded(
                child: _WallList(
                  headerNote:
                      'Muro público resumido de la promoción seleccionada dentro de tu colegio.',
                  publicaciones:
                      state.getPublicacionesPromocion(activePromoId),
                  onRefresh: state.refreshWorkspace,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WallList extends StatelessWidget {
  final String headerNote;
  final List<Publicacion> publicaciones;
  final Future<void> Function() onRefresh;

  const _WallList({
    required this.headerNote,
    required this.publicaciones,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final myUserId = state.usuarioActual?.id;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    headerNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (publicaciones.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Aún no hay publicaciones en este muro. ¡Comparte la primera novedad!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ),
            )
          else
            ...publicaciones.map((pub) {
              final destacado = pub.esFijado || pub.esAnuncio;
              final puedeBorrar = pub.usuarioId == myUserId ||
                  state.esDelegado ||
                  state.esAdmin;
              final fecha = DateFormat('dd MMM · HH:mm').format(pub.createdAt);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  color: destacado ? AppColors.secondarySoft : AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: destacado ? AppColors.secondary : AppColors.divider,
                      width: destacado ? 1.5 : 0.8,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (destacado) ...[
                          Row(
                            children: [
                              const Icon(
                                Icons.campaign_rounded,
                                size: 16,
                                color: Color(0xFF8B5E0A),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'ANUNCIO OFICIAL FIJADO',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: const Color(0xFF8B5E0A),
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: AppColors.surfaceVariant,
                              backgroundImage: (pub.autorFotoUrl != null &&
                                      pub.autorFotoUrl!.isNotEmpty)
                                  ? NetworkImage(pub.autorFotoUrl!)
                                  : null,
                              child: (pub.autorFotoUrl == null ||
                                      pub.autorFotoUrl!.isEmpty)
                                  ? Text(
                                      pub.autorNombre.isNotEmpty
                                          ? pub.autorNombre[0].toUpperCase()
                                          : 'M',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pub.autorNombre,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  Text(
                                    fecha,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (puedeBorrar)
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 19,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () =>
                                    state.eliminarPublicacion(pub.id),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          pub.contenido,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        if (pub.imagenUrl != null &&
                            pub.imagenUrl!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              pub.imagenUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

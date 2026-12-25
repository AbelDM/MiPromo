import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../widgets/memory_card.dart';

class GaleriaScreen extends StatefulWidget {
  const GaleriaScreen({super.key});

  @override
  State<GaleriaScreen> createState() => _GaleriaScreenState();
}

class _GaleriaScreenState extends State<GaleriaScreen> {
  CategoriaRecuerdo? _filtro; // null = Todas

  Future<void> _abrirDialogoSubirFoto(BuildContext context) async {
    final descCtrl = TextEditingController();
    final anioCtrl = TextEditingController(
      text: '${context.read<AppState>().promocionActual.anioEgreso}',
    );
    var categoria = CategoriaRecuerdo.epocaEscolar;
    File? selectedFile;
    var subiendo = false;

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
                      'Subir recuerdo al álbum',
                      style: Theme.of(ctx).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'La foto se comprime automáticamente antes de subirla a Supabase para ahorrar tus datos móviles.',
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    if (selectedFile != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.file(selectedFile!, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    OutlinedButton.icon(
                      onPressed: subiendo
                          ? null
                          : () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(
                                source: ImageSource.gallery,
                              );
                              if (picked == null) return;
                              setSheetState(
                                () => selectedFile = File(picked.path),
                              );
                            },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(
                        selectedFile != null
                            ? 'Cambiar foto seleccionada'
                            : 'Elegir foto de mi galería',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Época escolar')),
                            selected:
                                categoria == CategoriaRecuerdo.epocaEscolar,
                            onSelected: subiendo
                                ? null
                                : (_) => setSheetState(
                                      () => categoria =
                                          CategoriaRecuerdo.epocaEscolar,
                                    ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Reencuentros')),
                            selected:
                                categoria == CategoriaRecuerdo.reencuentros,
                            onSelected: subiendo
                                ? null
                                : (_) => setSheetState(
                                      () => categoria =
                                          CategoriaRecuerdo.reencuentros,
                                    ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: anioCtrl,
                      enabled: !subiendo,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Año aproximado de la foto',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      enabled: !subiendo,
                      maxLength: 100,
                      decoration: const InputDecoration(
                        labelText: 'Descripción corta',
                        hintText: 'Ej. Paseo a Chosica con 5to "A"',
                        prefixIcon: Icon(Icons.short_text_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: subiendo
                          ? null
                          : () async {
                              if (selectedFile == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Primero selecciona una foto de tu galería.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              if (descCtrl.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text('Agrega una breve descripción.'),
                                  ),
                                );
                                return;
                              }
                              setSheetState(() => subiendo = true);
                              final anio = int.tryParse(anioCtrl.text.trim()) ??
                                  DateTime.now().year;
                              final state = context.read<AppState>();
                              final ok = await state.subirRecuerdo(
                                file: selectedFile!,
                                categoria: categoria,
                                descripcionCorta: descCtrl.text,
                                anioFoto: anio,
                              );
                              if (!ctx.mounted) return;
                              if (ok) {
                                Navigator.of(ctx).pop();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Recuerdo comprimido y guardado en el álbum.',
                                      ),
                                    ),
                                  );
                                }
                              } else {
                                setSheetState(() => subiendo = false);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        state.errorMessage ??
                                            'Error al subir la foto.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                      icon: subiendo
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        subiendo ? 'Comprimiendo y subiendo...' : 'Guardar en el álbum',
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

  void _mostrarDetalle(BuildContext context, Recuerdo rec) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.network(rec.imagenUrl, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${rec.anioFoto} · ${rec.categoria == CategoriaRecuerdo.epocaEscolar ? "Época escolar" : "Reencuentros"}',
                    style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                          color: AppColors.secondary,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    rec.descripcionCorta,
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Subida por ${rec.autorNombre}',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cerrar'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final recuerdos = state.getRecuerdosPorCategoria(_filtro);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Galería de Recuerdos'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirDialogoSubirFoto(context),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Subir foto'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Todas'),
                    selected: _filtro == null,
                    onSelected: (_) => setState(() => _filtro = null),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Época escolar'),
                    selected: _filtro == CategoriaRecuerdo.epocaEscolar,
                    onSelected: (_) => setState(
                      () => _filtro = CategoriaRecuerdo.epocaEscolar,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Reencuentros'),
                    selected: _filtro == CategoriaRecuerdo.reencuentros,
                    onSelected: (_) => setState(
                      () => _filtro = CategoriaRecuerdo.reencuentros,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: recuerdos.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Todavía no hay fotos en esta categoría.\n¡Sé el primero en compartir un recuerdo!',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: state.refreshWorkspace,
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.80,
                      ),
                      itemCount: recuerdos.length,
                      itemBuilder: (context, index) {
                        final rec = recuerdos[index];
                        return MemoryCard(
                          recuerdo: rec,
                          onTap: () => _mostrarDetalle(context, rec),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

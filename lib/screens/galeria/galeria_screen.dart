import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../services/image_compression_service.dart';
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
    String? compressedPath;
    var comprimiendo = false;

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
                      'Las fotos se comprimen automáticamente en tu equipo para ahorrar datos móviles.',
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: comprimiendo
                          ? null
                          : () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(
                                source: ImageSource.gallery,
                              );
                              if (picked == null) return;
                              setSheetState(() => comprimiendo = true);
                              final compressed =
                                  await ImageCompressionService.compressImage(
                                File(picked.path),
                              );
                              setSheetState(() {
                                compressedPath = compressed.path;
                                comprimiendo = false;
                              });
                            },
                      icon: comprimiendo
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.photo_library_outlined),
                      label: Text(
                        compressedPath != null
                            ? 'Foto lista y comprimida ✓ (cambiar)'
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
                            onSelected: (_) => setSheetState(
                              () => categoria = CategoriaRecuerdo.epocaEscolar,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Reencuentros')),
                            selected:
                                categoria == CategoriaRecuerdo.reencuentros,
                            onSelected: (_) => setSheetState(
                              () => categoria = CategoriaRecuerdo.reencuentros,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: anioCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Año aproximado de la foto',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      maxLength: 100,
                      decoration: const InputDecoration(
                        labelText: 'Descripción corta',
                        hintText: 'Ej. Paseo a Chosica con 5to "A"',
                        prefixIcon: Icon(Icons.short_text_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (descCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Agrega una breve descripción.'),
                            ),
                          );
                          return;
                        }
                        final anio = int.tryParse(anioCtrl.text.trim()) ??
                            DateTime.now().year;
                        context.read<AppState>().agregarRecuerdo(
                              categoria: categoria,
                              descripcionCorta: descCtrl.text,
                              anioFoto: anio,
                              localFilePath: compressedPath,
                            );
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Recuerdo agregado al álbum.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: const Text('Guardar en el álbum'),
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
              child: rec.localFilePath != null
                  ? Image.file(File(rec.localFilePath!), fit: BoxFit.cover)
                  : Image.network(rec.imagenUrl, fit: BoxFit.cover),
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
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
        ],
      ),
    );
  }
}

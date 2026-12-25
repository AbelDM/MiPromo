enum CategoriaRecuerdo { epocaEscolar, reencuentros }

class Recuerdo {
  final String id;
  final String promocionId;
  final String? seccionId;
  final String usuarioId;
  final String autorNombre;
  final String imagenUrl;
  final CategoriaRecuerdo categoria;
  final String descripcionCorta;
  final int anioFoto;
  final String? localFilePath;

  const Recuerdo({
    required this.id,
    required this.promocionId,
    this.seccionId,
    required this.usuarioId,
    required this.autorNombre,
    required this.imagenUrl,
    required this.categoria,
    required this.descripcionCorta,
    required this.anioFoto,
    this.localFilePath,
  });
}

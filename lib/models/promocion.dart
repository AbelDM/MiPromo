class Promocion {
  final String id;
  final String colegioId;
  final int anioEgreso;
  final String nombrePromo;
  final String? himnoOCancion;
  final String? fotoPortadaUrl;

  const Promocion({
    required this.id,
    required this.colegioId,
    required this.anioEgreso,
    required this.nombrePromo,
    this.himnoOCancion,
    this.fotoPortadaUrl,
  });

  Promocion copyWith({
    String? nombrePromo,
    String? himnoOCancion,
    String? fotoPortadaUrl,
  }) {
    return Promocion(
      id: id,
      colegioId: colegioId,
      anioEgreso: anioEgreso,
      nombrePromo: nombrePromo ?? this.nombrePromo,
      himnoOCancion: himnoOCancion ?? this.himnoOCancion,
      fotoPortadaUrl: fotoPortadaUrl ?? this.fotoPortadaUrl,
    );
  }

  factory Promocion.fromJson(Map<String, dynamic> json) => Promocion(
        id: json['id'] as String,
        colegioId: json['colegio_id'] as String,
        anioEgreso: json['anio_egreso'] as int,
        nombrePromo: json['nombre_promo'] as String,
        himnoOCancion: json['himno_o_cancion'] as String?,
        fotoPortadaUrl: json['foto_portada_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'colegio_id': colegioId,
        'anio_egreso': anioEgreso,
        'nombre_promo': nombrePromo,
        'himno_o_cancion': himnoOCancion,
        'foto_portada_url': fotoPortadaUrl,
      };
}

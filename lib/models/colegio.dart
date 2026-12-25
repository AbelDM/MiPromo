class Colegio {
  final String id;
  final String nombre;
  final String ciudad;
  final String? logoUrl;
  final bool verificado;

  const Colegio({
    required this.id,
    required this.nombre,
    required this.ciudad,
    this.logoUrl,
    this.verificado = false,
  });

  factory Colegio.fromJson(Map<String, dynamic> json) => Colegio(
        id: json['id'] as String,
        nombre: json['nombre'] as String,
        ciudad: json['ciudad'] as String,
        logoUrl: json['logo_url'] as String?,
        verificado: json['verificado'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'ciudad': ciudad,
        'logo_url': logoUrl,
        'verificado': verificado,
      };
}

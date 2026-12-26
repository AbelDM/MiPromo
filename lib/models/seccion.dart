class Seccion {
  final String id;
  final String promocionId;
  final String nombreSeccion;
  final String? tutorNombre;
  final String? delegadoUserId;
  final String? whatsappGroupUrl;

  const Seccion({
    required this.id,
    required this.promocionId,
    required this.nombreSeccion,
    this.tutorNombre,
    this.delegadoUserId,
    this.whatsappGroupUrl,
  });

  Seccion copyWith({
    String? nombreSeccion,
    String? tutorNombre,
    String? delegadoUserId,
    String? whatsappGroupUrl,
  }) {
    return Seccion(
      id: id,
      promocionId: promocionId,
      nombreSeccion: nombreSeccion ?? this.nombreSeccion,
      tutorNombre: tutorNombre ?? this.tutorNombre,
      delegadoUserId: delegadoUserId ?? this.delegadoUserId,
      whatsappGroupUrl: whatsappGroupUrl ?? this.whatsappGroupUrl,
    );
  }

  factory Seccion.fromJson(Map<String, dynamic> json) => Seccion(
        id: json['id'] as String,
        promocionId: json['promocion_id'] as String,
        nombreSeccion: json['nombre_seccion'] as String? ?? '',
        tutorNombre: json['tutor_nombre'] as String?,
        delegadoUserId: json['delegado_user_id'] as String?,
        whatsappGroupUrl: json['whatsapp_group_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'promocion_id': promocionId,
        'nombre_seccion': nombreSeccion,
        'tutor_nombre': tutorNombre,
        'delegado_user_id': delegadoUserId,
        'whatsapp_group_url': whatsappGroupUrl,
      };
}

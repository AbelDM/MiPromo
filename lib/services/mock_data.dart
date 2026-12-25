import '../models/models.dart';

/// Datos de prueba realistas de un colegio emblemático en Perú
/// para probar el MVP completo de inmediato en emulador o celular.
class MockData {
  MockData._();

  static const List<Colegio> colegios = [
    Colegio(
      id: 'col-1',
      nombre: 'I.E. Emblemática Ricardo Palma',
      ciudad: 'Lima, Perú',
      verificado: true,
    ),
    Colegio(
      id: 'col-2',
      nombre: 'Colegio Nacional Ntra. Sra. de Guadalupe',
      ciudad: 'Lima, Perú',
      verificado: true,
    ),
    Colegio(
      id: 'col-3',
      nombre: 'Colegio Nacional de la Independencia Americana',
      ciudad: 'Arequipa, Perú',
      verificado: true,
    ),
  ];

  static const Promocion promocionDemo = Promocion(
    id: 'promo-2006',
    colegioId: 'col-1',
    anioEgreso: 2006,
    nombrePromo: 'Bodas de Porcelana 2006',
    himnoOCancion: 'Cuando pienses en volver — Pedro Suárez-Vértiz',
    fotoPortadaUrl:
        'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=900&q=75',
  );

  static const List<Seccion> seccionesDemo = [
    Seccion(
      id: 'sec-5a',
      promocionId: 'promo-2006',
      nombreSeccion: '5to "A"',
      tutorNombre: 'Prof. Jorge Luis Mendoza',
      delegadoUserId: 'usr-1',
    ),
    Seccion(
      id: 'sec-5b',
      promocionId: 'promo-2006',
      nombreSeccion: '5to "B"',
      tutorNombre: 'Prof. Carmen Rosa Salazar',
      delegadoUserId: 'usr-6',
    ),
  ];

  static const List<Usuario> usuariosDemo = [
    Usuario(
      id: 'usr-1',
      nombreCompleto: 'Abel Daza Morales',
      correo: 'abel.daza@mipromo.pe',
      fotoActualUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&q=75',
      fotoEscolarUrl:
          'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=400&q=75',
      ciudadActual: 'Lima, Perú',
      ocupacion: 'Arquitecto de Software',
      whatsapp: '51994447715',
      estadoVerificacion: EstadoVerificacion.aprobado,
      mostrarOcupacion: true,
      mostrarCiudad: true,
      mostrarWhatsapp: true,
    ),
    Usuario(
      id: 'usr-2',
      nombreCompleto: 'Fiorella Huamán Castillo',
      correo: 'fiorella.huaman@correo.pe',
      fotoActualUrl:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400&q=75',
      fotoEscolarUrl:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=400&q=75',
      ciudadActual: 'Lima, Perú',
      ocupacion: 'Médica Pediatra',
      whatsapp: '51987654321',
      estadoVerificacion: EstadoVerificacion.aprobado,
      mostrarOcupacion: true,
      mostrarCiudad: true,
      mostrarWhatsapp: false,
    ),
    Usuario(
      id: 'usr-3',
      nombreCompleto: 'Renzo Paredes Villanueva',
      correo: 'renzo.paredes@correo.pe',
      fotoActualUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400&q=75',
      fotoEscolarUrl:
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=400&q=75',
      ciudadActual: 'Arequipa, Perú',
      ocupacion: 'Ingeniero Civil',
      whatsapp: '51981234567',
      estadoVerificacion: EstadoVerificacion.aprobado,
      mostrarOcupacion: true,
      mostrarCiudad: true,
      mostrarWhatsapp: true,
    ),
    Usuario(
      id: 'usr-4',
      nombreCompleto: 'Lucía Chávez Romero',
      correo: 'lucia.chavez@correo.pe',
      fotoActualUrl:
          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400&q=75',
      fotoEscolarUrl:
          'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=400&q=75',
      ciudadActual: 'Madrid, España',
      ocupacion: 'Diseñadora Gráfica',
      estadoVerificacion: EstadoVerificacion.aprobado,
      mostrarOcupacion: true,
      mostrarCiudad: false,
      mostrarWhatsapp: false,
    ),
    Usuario(
      id: 'usr-5',
      nombreCompleto: 'Diego Torres Navarro',
      correo: 'diego.torres@correo.pe',
      fotoActualUrl:
          'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400&q=75',
      ciudadActual: 'Trujillo, Perú',
      ocupacion: 'Contador Público',
      estadoVerificacion: EstadoVerificacion.aprobado,
      mostrarOcupacion: false,
      mostrarCiudad: true,
      mostrarWhatsapp: false,
    ),
    // Sección 5to "B"
    Usuario(
      id: 'usr-6',
      nombreCompleto: 'Valeria Quispe Mendoza',
      correo: 'valeria.quispe@correo.pe',
      fotoActualUrl:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400&q=75',
      fotoEscolarUrl:
          'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?w=400&q=75',
      ciudadActual: 'Lima, Perú',
      ocupacion: 'Abogada Corporativa',
      whatsapp: '51999111222',
      estadoVerificacion: EstadoVerificacion.aprobado,
      mostrarOcupacion: true,
      mostrarCiudad: true,
      mostrarWhatsapp: true,
    ),
    Usuario(
      id: 'usr-7',
      nombreCompleto: 'Giancarlo Vargas Ríos',
      correo: 'giancarlo.vargas@correo.pe',
      fotoActualUrl:
          'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=400&q=75',
      fotoEscolarUrl:
          'https://images.unsplash.com/photo-1504257432389-52343af06ae3?w=400&q=75',
      ciudadActual: 'Cusco, Perú',
      ocupacion: 'Chef y Emprendedor',
      whatsapp: '51977333444',
      estadoVerificacion: EstadoVerificacion.aprobado,
      mostrarOcupacion: true,
      mostrarCiudad: true,
      mostrarWhatsapp: true,
    ),
    Usuario(
      id: 'usr-8',
      nombreCompleto: 'Milagros Espinoza León',
      correo: 'milagros.espinoza@correo.pe',
      fotoActualUrl:
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400&q=75',
      ciudadActual: 'Piura, Perú',
      ocupacion: 'Docente Universitaria',
      estadoVerificacion: EstadoVerificacion.aprobado,
      mostrarOcupacion: true,
      mostrarCiudad: true,
      mostrarWhatsapp: false,
    ),
    // Solicitudes pendientes para el Panel de Delegado (5to "A")
    Usuario(
      id: 'usr-9',
      nombreCompleto: 'Sebastián Rojas Delgado',
      correo: 'sebastian.rojas@correo.pe',
      ciudadActual: 'Lima, Perú',
      ocupacion: 'Administrador de Empresas',
      estadoVerificacion: EstadoVerificacion.pendiente,
      mostrarOcupacion: true,
      mostrarCiudad: true,
      mostrarWhatsapp: false,
    ),
    Usuario(
      id: 'usr-10',
      nombreCompleto: 'Andrea Campos Gutiérrez',
      correo: 'andrea.campos@correo.pe',
      ciudadActual: 'Chiclayo, Perú',
      ocupacion: 'Psicóloga Clínica',
      estadoVerificacion: EstadoVerificacion.pendiente,
      mostrarOcupacion: true,
      mostrarCiudad: true,
      mostrarWhatsapp: false,
    ),
  ];

  static const List<MiembroSeccion> miembrosDemo = [
    MiembroSeccion(
      id: 'm-1',
      usuarioId: 'usr-1',
      seccionId: 'sec-5a',
      rol: RolSeccion.delegado,
    ),
    MiembroSeccion(id: 'm-2', usuarioId: 'usr-2', seccionId: 'sec-5a'),
    MiembroSeccion(id: 'm-3', usuarioId: 'usr-3', seccionId: 'sec-5a'),
    MiembroSeccion(id: 'm-4', usuarioId: 'usr-4', seccionId: 'sec-5a'),
    MiembroSeccion(id: 'm-5', usuarioId: 'usr-5', seccionId: 'sec-5a'),
    MiembroSeccion(
      id: 'm-6',
      usuarioId: 'usr-6',
      seccionId: 'sec-5b',
      rol: RolSeccion.delegado,
    ),
    MiembroSeccion(id: 'm-7', usuarioId: 'usr-7', seccionId: 'sec-5b'),
    MiembroSeccion(id: 'm-8', usuarioId: 'usr-8', seccionId: 'sec-5b'),
    MiembroSeccion(id: 'm-9', usuarioId: 'usr-9', seccionId: 'sec-5a'),
    MiembroSeccion(id: 'm-10', usuarioId: 'usr-10', seccionId: 'sec-5a'),
  ];

  static List<Evento> get eventosDemo => [
        Evento(
          id: 'evt-1',
          promocionId: 'promo-2006',
          titulo: 'Almuerzo de Reencuentro — 20 Años',
          fecha: DateTime.now().add(const Duration(days: 18)),
          lugar: 'Restaurante La Rosa Náutica, Miraflores, Lima',
          descripcion:
              'Celebramos dos décadas desde nuestra graduación. Trae tus fotos impresas del colegio para digitalizarlas juntos.',
          creadoPor: 'usr-1',
        ),
        Evento(
          id: 'evt-2',
          promocionId: 'promo-2006',
          seccionId: 'sec-5a',
          titulo: 'Pichanga y Cevichada Inter-Secciones',
          fecha: DateTime.now().add(const Duration(days: 42)),
          lugar: 'Complejo Deportivo Los Próceres, Surco',
          descripcion:
              'Partido amistoso 5to "A" vs 5to "B" seguido de almuerzo familiar. Todos bienvenidos con sus familias.',
          creadoPor: 'usr-6',
        ),
      ];

  static const List<AsistenciaEvento> asistenciasDemo = [
    AsistenciaEvento(
      id: 'a-1',
      eventoId: 'evt-1',
      usuarioId: 'usr-1',
      estado: EstadoAsistencia.voy,
    ),
    AsistenciaEvento(
      id: 'a-2',
      eventoId: 'evt-1',
      usuarioId: 'usr-2',
      estado: EstadoAsistencia.voy,
    ),
    AsistenciaEvento(
      id: 'a-3',
      eventoId: 'evt-1',
      usuarioId: 'usr-3',
      estado: EstadoAsistencia.talVez,
    ),
    AsistenciaEvento(
      id: 'a-4',
      eventoId: 'evt-1',
      usuarioId: 'usr-4',
      estado: EstadoAsistencia.noPuedo,
    ),
    AsistenciaEvento(
      id: 'a-5',
      eventoId: 'evt-1',
      usuarioId: 'usr-6',
      estado: EstadoAsistencia.voy,
    ),
    AsistenciaEvento(
      id: 'a-6',
      eventoId: 'evt-2',
      usuarioId: 'usr-1',
      estado: EstadoAsistencia.talVez,
    ),
    AsistenciaEvento(
      id: 'a-7',
      eventoId: 'evt-2',
      usuarioId: 'usr-3',
      estado: EstadoAsistencia.voy,
    ),
    AsistenciaEvento(
      id: 'a-8',
      eventoId: 'evt-2',
      usuarioId: 'usr-7',
      estado: EstadoAsistencia.voy,
    ),
  ];

  static const List<Recuerdo> recuerdosDemo = [
    Recuerdo(
      id: 'rec-1',
      promocionId: 'promo-2006',
      seccionId: 'sec-5a',
      usuarioId: 'usr-1',
      autorNombre: 'Abel Daza Morales',
      imagenUrl:
          'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=800&q=75',
      categoria: CategoriaRecuerdo.epocaEscolar,
      descripcionCorta: 'Ceremonia de graduación en el patio principal.',
      anioFoto: 2006,
    ),
    Recuerdo(
      id: 'rec-2',
      promocionId: 'promo-2006',
      seccionId: 'sec-5a',
      usuarioId: 'usr-2',
      autorNombre: 'Fiorella Huamán Castillo',
      imagenUrl:
          'https://images.unsplash.com/photo-1509062522246-3755977927d7?w=800&q=75',
      categoria: CategoriaRecuerdo.epocaEscolar,
      descripcionCorta: 'Último día de clases en el aula de 5to "A".',
      anioFoto: 2006,
    ),
    Recuerdo(
      id: 'rec-3',
      promocionId: 'promo-2006',
      seccionId: 'sec-5b',
      usuarioId: 'usr-6',
      autorNombre: 'Valeria Quispe Mendoza',
      imagenUrl:
          'https://images.unsplash.com/photo-1529156069898-49953e39b3ac?w=800&q=75',
      categoria: CategoriaRecuerdo.epocaEscolar,
      descripcionCorta: 'Viaje de promoción a Cusco — Plaza de Armas.',
      anioFoto: 2006,
    ),
    Recuerdo(
      id: 'rec-4',
      promocionId: 'promo-2006',
      usuarioId: 'usr-3',
      autorNombre: 'Renzo Paredes Villanueva',
      imagenUrl:
          'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?w=800&q=75',
      categoria: CategoriaRecuerdo.reencuentros,
      descripcionCorta: 'Cena de los 10 años de egresados en Barranco.',
      anioFoto: 2016,
    ),
    Recuerdo(
      id: 'rec-5',
      promocionId: 'promo-2006',
      usuarioId: 'usr-7',
      autorNombre: 'Giancarlo Vargas Ríos',
      imagenUrl:
          'https://images.unsplash.com/photo-1528605248644-14dd04022da1?w=800&q=75',
      categoria: CategoriaRecuerdo.reencuentros,
      descripcionCorta: 'Almuerzo navideño de la promo en Surco.',
      anioFoto: 2024,
    ),
    Recuerdo(
      id: 'rec-6',
      promocionId: 'promo-2006',
      seccionId: 'sec-5a',
      usuarioId: 'usr-1',
      autorNombre: 'Abel Daza Morales',
      imagenUrl:
          'https://images.unsplash.com/photo-1543269865-cbf427effbad?w=800&q=75',
      categoria: CategoriaRecuerdo.reencuentros,
      descripcionCorta: 'Café de coordinación para el reencuentro 2026.',
      anioFoto: 2025,
    ),
  ];
}

# MiPromo — Anuario Vivo Escolar

Aplicación móvil en **Flutter (Android e iOS)** diseñada como un **"Anuario Vivo"** para exalumnos de colegios, enfocada en privacidad por diseño, nostalgia moderna y simplicidad, sin algoritmos ni feeds invasivos.

- **Jerarquía principal:** `Colegio > Año > Promoción > Secciones`
- **Autor:** Abel Daza (soporte opcional: +51 994447715)

---

## Identidad Visual ("Nostalgia Moderna")

Implementada en Material 3 dentro de `lib/core/theme/app_theme.dart`:
- **Primario:** `#1E3A5F` (Azul Marino Escolar)
- **Secundario / Acento:** `#D99B26` (Ámbar / Dorado Anuario)
- **Fondo (Modo claro):** `#F8F6F1` (Crema Papel Suave)
- **Superficies / Tarjetas:** `#FFFFFF` con bordes redondeados (`16px`) y elevación mínima
- **Tipografía (`google_fonts`):** *Merriweather* (portadas y títulos) e *Inter* (cuerpo, listas y botones)
- **Estados:** Verde Aprobado / Voy (`#16A34A`), Ámbar Pendiente / Tal vez (`#D97706`), Rojo suave No puedo (`#DC2626`)

---

## Estructura del Proyecto

```text
lib/
├── main.dart
├── core/
│   ├── constants/app_constants.dart
│   └── theme/app_theme.dart
├── models/
│   ├── colegio.dart
│   ├── evento.dart
│   ├── models.dart
│   ├── promocion.dart
│   ├── recuerdo.dart
│   ├── seccion.dart
│   └── usuario.dart
├── services/
│   ├── app_state.dart
│   ├── image_compression_service.dart
│   ├── mock_data.dart
│   └── supabase_service.dart
├── widgets/
│   ├── classmate_card.dart
│   ├── event_card.dart
│   ├── memory_card.dart
│   └── promo_header_card.dart
└── screens/
    ├── anuario/anuario_screen.dart
    ├── auth/auth_screen.dart
    ├── delegado/delegado_screen.dart
    ├── galeria/galeria_screen.dart
    ├── home/
    │   ├── home_screen.dart
    │   └── main_shell.dart
    ├── onboarding/
    │   ├── onboarding_screen.dart
    │   └── pending_approval_screen.dart
    └── perfil/perfil_screen.dart

supabase/
└── schema.sql
```

---

## Módulos Incluidos (Fase 1 — MVP)

1. **Autenticación y Onboarding Jerárquico:** Registro/ingreso simple + flujo guiado `Colegio -> Año -> Promoción -> Sección` (solicitud `pendiente` si la sección ya existe, o creación automática como primer `Delegado`). Incluye accesos rápidos para probar el demo de inmediato.
2. **Inicio (Mi Promo):** Portada de colegio/año/promoción, próximos reencuentros con confirmación (*Voy / Tal vez / No puedo*) y vista previa de las últimas fotos.
3. **Anuario por Secciones:** Directorio de tu sección + selector rápido de otras secciones del mismo año, alternador entre **foto actual y foto escolar**, respeto estricto a los controles de privacidad y botón **Invitar por WhatsApp**.
4. **Galería de Recuerdos:** Cuadrícula filtrable por **Época escolar** y **Reencuentros**, con subida rápida y compresión local automática (`flutter_image_compress`).
5. **Mi Perfil y Control de Privacidad:** Edición de datos e interruptores claros (*Mostrar mi ocupación*, *Mostrar mi ciudad actual* y *Botón de WhatsApp*, desactivado por defecto).
6. **Panel básico de Delegado:** Visible solo para rol `delegado`, con aprobación/rechazo rápido de solicitudes y edición de datos de la promoción/sección.

---

## Cómo ejecutar el proyecto

1. Genera las carpetas nativas de Android e iOS (si aún no existen en tu entorno local):
   ```bash
   flutter create . --org pe.mipromo --project-name mi_promo
   ```
2. Instala las dependencias:
   ```bash
   flutter pub get
   ```
3. Ejecuta en emulador o celular (incluye datos de prueba realistas de un colegio en Perú):
   ```bash
   flutter run
   ```
4. **(Opcional) Conectar con Supabase:**
   - Ejecuta el archivo `supabase/schema.sql` en el **SQL Editor** de tu proyecto en Supabase.
   - Lanza la app pasando tus credenciales:
     ```bash
     flutter run --dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co --dart-define=SUPABASE_ANON_KEY=tu_anon_key
     ```

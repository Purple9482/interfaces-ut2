# lista_voz · Lista controlada por voz

**Módulo:** 0488 Desarrollo de interfaces · 2º DAM · curso 2026/2027
**Unidad:** UT2 Generación de interfaces naturales · **Actividad 1**
**Criterios:** RA2.b (interfaz natural) y RA2.c (reconocimiento de voz)

App Flutter con una lista de elementos que se maneja con la voz: el usuario pulsa el micrófono, dice una orden,
la app la ejecuta y responde en voz alta. Todo lo que se hace con la voz se puede hacer también con botones.

## Capturas

![La app en el móvil](capturas/lista_voz_app.png)

<!-- Añade aquí más capturas: escuchando, SnackBar de orden no entendida, micrófono deshabilitado... -->

## Qué hace

| Orden (voz o botón) | Sinónimos | Respuesta hablada |
|---|---|---|
| Añadir | añadir, añade, nuevo, crear | «Añadido el elemento 3» |
| Borrar | borrar, borra, eliminar, quitar | «Borrado el elemento 3» o «La lista está vacía» |
| Leer | leer, lee, cuántos, lista | «Hay 3 elementos» |
| Ayuda | ayuda, comandos | Enumera las órdenes disponibles |

- No distingue mayúsculas ni tildes: «Añade», «anade» y «AÑADIR» dan el mismo resultado.
- Reconoce la orden dentro de una frase: «por favor añade uno» → añadir.
- Si no entiende la orden, muestra un SnackBar con lo que ha oído y cómo pedir ayuda.

## Cómo ejecutarla

Requisitos: Flutter, Android SDK y un móvil Android (o emulador con micrófono).

```bash
flutter pub get
flutter test      # pruebas unitarias
flutter run       # con el dispositivo Android conectado
```

La primera vez, Android pide permiso de micrófono. Está declarado en
`android/app/src/main/AndroidManifest.xml` (`RECORD_AUDIO`, `INTERNET` y las consultas a los servicios de
reconocimiento y síntesis de voz).

## Estructura

| Archivo | Contenido |
|---|---|
| `lib/comandos.dart` | `enum Comando` y `interpretarComando` (Dart puro, sin Flutter) |
| `lib/lista_elementos.dart` | Lógica de la lista y frases de respuesta (Dart puro) |
| `lib/main.dart` | Pantalla: reconocimiento y síntesis de voz, botones y feedback |
| `test/comandos_test.dart` | Pruebas unitarias de las órdenes y de la lista |

La interpretación de órdenes y la lógica de la lista están separadas de la interfaz, de modo que se prueban sin
emulador.

## Decisiones de diseño

- **Interpretación en Dart puro.** Así se prueba con `flutter test`, sin micrófono ni dispositivo.
- **Palabras completas.** «ayudante» no se interpreta como «ayuda»; se compara cada palabra de la frase con los
  sinónimos ya normalizados.
- **Feedback visible.** El botón del micrófono cambia de icono y de color mientras escucha, y debajo se muestran
  la transcripción en directo y la última orden reconocida. El texto de la transcripción es una región viva
  (`Semantics(liveRegion: true)`) para que los lectores de pantalla anuncien los cambios.
- **Degradación elegante.** Sin permiso o sin servicio de voz, el micrófono queda deshabilitado con un texto que
  explica el motivo y la app sigue funcionando con los botones.
- **Se detiene la síntesis antes de escuchar**, para que el reconocimiento no oiga la respuesta hablada anterior.
- **Liberación de recursos.** En `dispose()` se detienen el reconocimiento y la síntesis.
- **Zona segura.** El cuerpo va en un `SafeArea` para que los botones no queden tapados por la barra de
  navegación de Android (se detectó al probar en el móvil).

## Pruebas

- **Pruebas unitarias:** `flutter test` — _(anota aquí el resultado, por ejemplo «11 pruebas, todas pasan»)_.
- **Probado en:** _(modelo de móvil y versión de Android)_.

## Reflexión

### 1. ¿Reconocimiento en el dispositivo o en un servidor?

En Android, `speech_to_text` usa el reconocedor del sistema (normalmente el servicio de Google). Puede trabajar
**en el dispositivo**, si está descargado el paquete de voz sin conexión del idioma, o **en un servidor**,
enviando el audio.

**Prueba en modo avión:** _(escribe aquí lo que ocurrió: ¿reconoció la orden? ¿dio error?)_

- Si reconoce con el modo avión activado, el reconocimiento se hace en el dispositivo.
- Si no reconoce o da error de red, el audio se envía a un servidor.

| Criterio | En el dispositivo | En un servidor |
|---|---|---|
| **Privacidad** | El audio no sale del móvil. | El audio viaja a un tercero y puede conservarse; hay que informar al usuario. |
| **Coste** | Sin coste por uso, pero ocupa almacenamiento (paquete de voz). | Gratuito para el usuario en el servicio del sistema; en una API propia, coste por minuto. Consume datos. |
| **Latencia** | Baja y estable, no depende de la red. | Depende de la conexión; con red mala hay retrasos o fallos. |
| **Plataforma** | Calidad e idiomas limitados al modelo instalado; varía entre fabricantes. | Más idiomas y mejor precisión, pero requiere conexión (de ahí el permiso `INTERNET`) y servicios de Google. |

### 2. Dos situaciones en las que no se puede usar la voz

1. **Entorno donde no se puede o no conviene hablar** (clase, biblioteca, ruido fuerte) **o usuario con
   dificultad para hablar** (afonía, discapacidad del habla, acento que el reconocedor no entiende).
   → Los botones Añadir, Borrar y Leer hacen exactamente lo mismo que la voz.
2. **Sin permiso de micrófono o sin servicio de reconocimiento** (permiso denegado, móvil sin servicios de
   Google, emulador sin micrófono).
   → El micrófono aparece deshabilitado con un texto que explica el motivo y la app sigue funcionando con los
   botones.

## Limitaciones y mejoras

- Las órdenes solo se reconocen en español.
- No se ha implementado la ampliación del selector de idioma (`DropdownMenu` con `locales()`).
- La lista no se guarda: al cerrar la app se pierde.

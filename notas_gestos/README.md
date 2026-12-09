# notas_gestos · Agitar para deshacer

**Módulo:** 0488 Desarrollo de interfaces · 2º DAM · curso 2026/2027
**Unidad:** UT2 Generación de interfaces naturales · **Actividad 2**
**Criterios:** RA2.b (interfaz natural) y RA2.d (detección del movimiento del cuerpo)

App Flutter de notas en la que agitar el móvil recupera la última nota borrada. El gesto es opcional y siempre
tiene una alternativa táctil, como exige el criterio 2.5.4 (Activación mediante movimiento) de WCAG 2.2.

## Capturas

![La app en el móvil](capturas/notas_gestos_app.png)

<!-- Añade más capturas: nota borrada con «Deshacer», «Nota recuperada al agitar», gesto desactivado... -->

## Qué hace

- Lista de notas con un campo para añadirlas.
- Cada nota se borra deslizándola (`Dismissible`) o con un `IconButton` con tooltip.
- Al borrar, aparece el SnackBar «Nota borrada» con la acción **Deshacer** (alternativa táctil).
- **Agitar el móvil** recupera la última nota borrada en su posición y muestra «Nota recuperada al agitar».
- Si no hay nada que deshacer, la sacudida no hace nada.
- Un interruptor «Agitar para deshacer» activa o desactiva el gesto, y un icono en la AppBar indica su estado.
- Si el dispositivo no tiene acelerómetro, el gesto se desactiva y avisa: «Este dispositivo no tiene acelerómetro».

## Cómo ejecutarla

Requisitos: Flutter, Android SDK y un móvil Android (los sensores del emulador se simulan en
Extended controls › Virtual sensors).

```bash
flutter pub get
flutter test      # pruebas unitarias
flutter run       # con el dispositivo Android conectado
```

En Android no hace falta ningún permiso para el acelerómetro con la frecuencia de muestreo utilizada.

## Estructura

| Archivo | Contenido |
|---|---|
| `lib/detector_agitado.dart` | `DetectorAgitado` (Dart puro): módulo √(x²+y²+z²), umbral y pausa |
| `lib/main.dart` | Notas, borrado, «Deshacer», suscripción al sensor e interruptor |
| `test/detector_agitado_test.dart` | Pruebas: reposo, sacudida, módulo 3D, umbral exacto, dentro de la pausa, pasada la pausa y parámetros |

## Decisiones de diseño

- **Detector en Dart puro.** `procesar(x, y, z, instante)` recibe el instante por parámetro en lugar de usar
  `DateTime.now()`, así la pausa se prueba sin esperar.
- **Pausa de 1 segundo.** Tras una sacudida se ignoran las lecturas durante ese tiempo, para que un solo gesto no
  cuente dos veces.
- **Se guarda la nota con su posición**, para restaurarla donde estaba (con la posición limitada al tamaño actual
  de la lista).
- **El gesto se puede desactivar** y, al hacerlo, se cancela la suscripción al sensor. También se cancela en
  `dispose()`.
- **Sin sensor**: si el flujo da error, se desactiva el interruptor y se avisa al usuario.

## Reflexión

### 1. Umbral: 10, 15 o 25 m/s²

Resultados caminando con el móvil en la mano:

| Umbral | ¿Se activa sin querer al caminar? | ¿Se detecta una sacudida deliberada? |
|---|---|---|
| 10 | _…_ | _…_ |
| 15 | _…_ | _…_ |
| 25 | _…_ | _…_ |

**Umbral elegido:** _…_ — porque _(explica con tus resultados)_.

Criterio general: el umbral debe quedar por encima de los picos del movimiento cotidiano y por debajo de una
sacudida voluntaria. Un umbral bajo provoca activaciones accidentales; uno alto obliga a sacudir con mucha fuerza,
lo que perjudica a personas con poca fuerza o movilidad reducida.

### 2. `userAccelerometerEventStream` y no `accelerometerEventStream`

`accelerometerEventStream` incluye la gravedad: con el móvil **en reposo** devuelve un módulo de unos 9,8 m/s²
en cualquier orientación, no 0. Con un umbral de 10, cualquier pequeño movimiento o ruido del sensor lo superaría
y habría falsos positivos constantes. Además, la gravedad ocuparía parte del margen del umbral y el resultado
dependería de la orientación del móvil.

`userAccelerometerEventStream` ya resta la gravedad: en reposo el módulo es ≈ 0 y el umbral mide solo el
movimiento del usuario.

### 3. WCAG 2.2 · criterio 2.5.4 «Activación mediante movimiento»

El criterio exige que lo que se activa con movimiento pueda hacerse también con otros medios, y que el movimiento
se pueda desactivar. La app cumple las dos condiciones:

1. **Alternativa mediante componentes de interfaz:** recuperar una nota también se hace con la acción «Deshacer»
   del SnackBar (y borrar tiene su `IconButton` además del deslizamiento).
2. **Se puede desactivar la respuesta al movimiento:** el interruptor «Agitar para deshacer» apaga el gesto y
   cancela la suscripción al sensor, evitando activaciones accidentales.

## Limitaciones y mejoras

- No se ha implementado la ampliación (`NavigationBar` con Notas y Papelera e inclinación del móvil).
- Solo se guarda la última nota borrada.
- Las notas no se guardan al cerrar la app.

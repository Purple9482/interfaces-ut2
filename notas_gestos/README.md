# notas_gestos · Agitar para deshacer

App Flutter (UT2 · RA2.b y RA2.d): notas donde agitar el móvil recupera la última nota borrada.
El gesto es opcional y siempre hay una alternativa táctil.

## Puesta en marcha

```bash
flutter create notas_gestos
cd notas_gestos
flutter pub add sensors_plus
# copia lib/ y test/ de esta carpeta sobre los del proyecto y borra test/widget_test.dart
flutter test
flutter run
```

No hace falta ningún permiso en Android para el acelerómetro a esta frecuencia de muestreo.

## Estructura

| Archivo | Contenido |
|---|---|
| `lib/detector_agitado.dart` | `DetectorAgitado` (Dart puro): módulo √(x²+y²+z²), umbral y pausa |
| `lib/main.dart` | Notas, `Dismissible`, SnackBar «Deshacer», suscripción al sensor, interruptor |
| `test/detector_agitado_test.dart` | 7 pruebas: reposo, sacudida, módulo 3D, umbral exacto, dentro de la pausa, pasada la pausa, parámetros |

## Reflexión

### 1. Umbral: 10, 15 o 25 m/s²

Resultados de caminar con el móvil en la mano (rellena con lo que midas):

| Umbral | ¿Falsos positivos al caminar? | ¿Se detecta una sacudida deliberada? |
|---|---|---|
| 10 | _…_ | _…_ |
| 15 | _…_ | _…_ |
| 25 | _…_ | _…_ |

Criterio para elegir: el umbral debe quedar **por encima de los picos del movimiento cotidiano** (caminar,
sacar el móvil del bolsillo) y **por debajo de una sacudida voluntaria sin esfuerzo**. Un umbral bajo (10) tiende a
disparar el gesto sin querer, y con `userAccelerometer` (sin gravedad) caminar suele dar picos bastante
menores, pero un paso fuerte o un tropiezo pueden acercarse. Uno alto (25) obliga a sacudir con mucha fuerza,
lo que excluye a personas con poca fuerza o movilidad reducida. **Hipótesis de partida: 15**, un compromiso
entre ambos; confírmalo o cámbialo con tu tabla.

### 2. `userAccelerometerEventStream` y no `accelerometerEventStream`

`accelerometerEventStream` incluye la gravedad: con el móvil **en reposo** devuelve un módulo ≈ 9,8 m/s² en
cualquier orientación, no 0. Esto tiene dos consecuencias:

- Con un umbral de 10, el móvil quieto estaría casi en el límite y cualquier pequeño movimiento o ruido del sensor
  lo superaría: **falsos positivos constantes**.
- Aunque se use 15, la gravedad ocupa parte del margen: la sacudida debería superar 15 m/s² *contando* los
  9,8 m/s² de la gravedad, así que el umbral real de movimiento sería de solo unos 5 m/s², y además dependería de la
  orientación del móvil.

`userAccelerometerEventStream` ya resta la gravedad: en reposo el módulo es ≈ 0 y el umbral mide solo el
movimiento del usuario, sea cual sea la orientación.

### 3. WCAG 2.2 · criterio 2.5.4 «Activación mediante movimiento»

El criterio exige que lo que se activa con movimiento del dispositivo pueda hacerse también de otra forma y
que el movimiento se pueda desactivar. La app cumple las dos condiciones:

1. **Alternativa mediante componentes de interfaz**: recuperar una nota también se hace con la acción
   «Deshacer» del SnackBar al borrarla (y borrar tiene su `IconButton` además del deslizamiento).
2. **Se puede desactivar la respuesta al movimiento**: el `SwitchListTile` «Agitar para deshacer» apaga el gesto
   y, al hacerlo, se cancela la suscripción al sensor, evitando activaciones accidentales.

## Ampliación

No incluida (`NavigationBar` con inclinación).

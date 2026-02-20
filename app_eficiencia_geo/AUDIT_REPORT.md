# ANÁLISIS DE EFICIENCIA Y ARQUITECTURA EN APPS GEOESPACIALES

**Autor:** [Tu Nombre]
**Fecha:** 2026-02-19
**Repositorio:** [URL de tu repositorio]

---

## 1. Auditoría técnica de software verde

### Comparativa técnica: geolocator vs location en Flutter

#### 1.1 Arquitectura interna
**geolocator (Baseflow)**
*   Usa `FusedLocationProviderClient` en Android y `CLLocationManager` en iOS.
*   Permite obtener la ubicación actual (`getCurrentPosition`) y un stream reactivo (`getPositionStream`).
*   Soporta precisión adaptable (`LocationAccuracy.low`, `high`, `bestForNavigation`).
*   Internamente delega el control al sistema operativo, lo que permite la optimización automática del sensor, el uso combinado de GPS + WiFi + Cell Towers y la reducción de polling activo innecesario.

**location (Lyokone)**
*   También usa `FusedLocationProviderClient` en Android.
*   Maneja su propio servicio en background y permite habilitar el modo background explícitamente.
*   Usa un sistema de actualización configurable por intervalo.
*   A diferencia de `geolocator`, tiende a mantener el servicio activo cuando está en segundo plano si no se configura correctamente.

#### 1.2 Consumo estimado de batería (mAh)
El consumo depende de la precisión solicitada, el intervalo de actualización y el uso en foreground o background. Estudios en foros técnicos y documentación oficial indican:

| Configuración | Consumo estimado |
| :--- | :--- |
| GPS alta precisión continuo | 30–50 mAh por hora |
| Balanced power mode | 10–25 mAh por hora |
| Low accuracy (red) | 5–10 mAh por hora |

**geolocator:** Permite configurar `distanceFilter`, usar `LocationAccuracy.low` y streams cancelables (evita procesos zombie).
*   **Impacto:** Menor consumo si se usa correctamente con stream controlado.

**location:** Puede mantener el servicio activo en segundo plano. Si `enableBackgroundMode(true)` se usa sin control, puede generar consumo continuo.
*   **Impacto:** Mayor riesgo de drenaje de batería si no se cancela el listener.

#### 1.3 Conclusión técnica de eficiencia energética
Para un despliegue prolongado en el campus UIDE, **geolocator** presenta menor riesgo de consumo innecesario gracias a su modelo basado en streams cancelables y mejor integración con el ciclo de vida del sistema. Permite un modelo reactivo controlado, reduce polling innecesario y favorece la optimización energética.

---

## 2. Refactorización y gestión de estados

### 2.1 Problema original
El uso de `setState` para actualizar la ubicación provoca reconstrucciones completas del widget y riesgos de fugas de memoria si los streams no se cancelan adecuadamente.
```dart
setState(() {
  userDistance = calculateDistance();
});
```

### 2.2 Solución implementada: Riverpod
Se implementó `flutter_riverpod` para gestionar el estado de manera reactiva y eficiente.

**Provider de ubicación:**
```dart
final locationProvider = StreamProvider<Position>((ref) {
  final stream = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.low, // Ahorro de batería
      distanceFilter: 20, // Solo notifica si se mueve 20m
    ),
  );
  return stream;
});
```

**Widget optimizado:**
El widget solo se reconstruye cuando el provider emite un nuevo valor.
```dart
Widget build(BuildContext context, WidgetRef ref) {
  final locationAsync = ref.watch(locationProvider);
  return locationAsync.when(
    data: (position) { ... }, 
    loading: () => ..., 
    error: (e, _) => ...
  );
}
```

**Justificación:**
*   Solo el widget que observa el provider se reconstruye.
*   No hay `setState` global ni innecesario.
*   Riverpod maneja el ciclo de vida automáticamente; el Stream se cancela cuando el provider no tiene oyentes.
*   Previene memory leaks y reduce el uso de CPU.

---

## 3. Estrategia de Lazy Loading de recursos 3D

### 3.1 Problema
Modelos 3D (.glb) promedio pesan entre 5 MB y 20 MB. Cargarlos al inicio aumenta drásticamente el uso de RAM y el consumo de datos, penalizando el tiempo de arranque.

### 3.2 Estrategia propuesta
**Paso 1: Detectar proximidad.** Se descarga solo si la distancia al objetivo es menor a 50m.
```dart
if (distance <= 50) {
  loadModelFromServer();
}
```
**Paso 2: Instanciar dinámicamente.** Se usan estados (`initial`, `loading`, `loaded`) para controlar el ciclo de vida del recurso.

### 3.3 Beneficios
*   **Sin Lazy Loading:** 4 modelos × 10 MB = 40 MB en memoria desde el inicio.
*   **Con Lazy Loading:** 0 MB iniciales. Solo se carga 1 modelo cuando es necesario. Reducción de hasta 75% uso RAM.
*   Evita Garbage Collection excesivo y lag en dispositivos de gama media.

---

## 4. Reflexión ética y pensamiento crítico

En mi criterio profesional, integrar IA en aplicaciones móviles no debe ser únicamente una decisión técnica, sino ética. Cuando implementamos un modelo de TensorFlow Lite para clasificar residuos en Loja, estamos trasladando una responsabilidad ambiental y social al algoritmo. Si el modelo fue entrenado con imágenes de residuos europeos o asiáticos, puede fallar al reconocer materiales típicos del contexto ecuatoriano, como empaques locales o residuos orgánicos específicos.

Para evitar sesgo, implementaría:
1.  **Recolección de dataset local en Loja.**
2.  **Validación cruzada** con imágenes reales del campus.
3.  **Auditoría manual** de falsos positivos y negativos.

Además, la integración de IA no debe convertirse en una excusa para implementar soluciones de fuerza bruta. Muchas veces el código sugerido por herramientas de IA propone loops continuos, streams sin cancelación o polling agresivo. Si se implementa sin criterio, esto degrada la batería y acorta la vida útil del dispositivo, contradiciendo los principios del software verde.

El software verde no es una tendencia, es una responsabilidad. Cada ciclo de CPU innecesario es energía consumida. En un campus universitario, donde cientos de estudiantes podrían usar la aplicación simultáneamente, una mala optimización multiplica su impacto ambiental.

---
**Nota:** Este documento debe ser exportado a PDF para la entrega final.

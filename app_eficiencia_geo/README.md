# Auditoría Eficiencia App Geoespacial

Este proyecto demuestra la optimización de una aplicación móvil geoespacial utilizando Flutter, enfocándose en "Green Software Engineering".

## Características Principales
- **Geolocalización Eficiente:** Uso de `geolocator` con filtros de distancia para minimizar el polling.
- **Gestión de Estado Reactiva:** Implementación de Riverpod para evitar reconstrucciones innecesarias (`setState`) y fugas de memoria.
- **Lazy Loading de Recursos:** Simulación de carga diferida de modelos 3D basada en proximidad (< 50m).

## Cómo ejecutar
1.  **Instalar dependencias:**
    ```bash
    flutter pub get
    ```
2.  **Ejecutar en dispositivo:**
    ```bash
    flutter run
    ```

## Justificación Técnica
Ver el documento `AUDIT_REPORT.md` para el análisis completo de eficiencia energética y arquitectura.

## Historial de Cambios (Refactorización)
1.  Refactor de `setState` a Riverpod.
2.  Implementación de `Streams` de ubicación con `distanceFilter: 10`.
3.  Lógica de Lazy Loading y manejo de errores.

# Umamusume Run — Videojuego Multiplataforma & Edición Android

Videojuego de carreras y gestión de progresión inspirado en la franquicia *Umamusume: Pretty Derby*, desarrollado originalmente para dispositivos Android nativos en **Kotlin** y migrado a una versión multiplataforma expandida (PC / Móvil) en **Godot Engine 4** con sincronización en la nube.

**Pruébalo en vivo:** [Jugar en itch.io (DmOwen)](https://dmowen.itch.io/umamusume-run)

---

## Características Principales

* **Arquitectura Multiplataforma:** Migración completa desde Android nativo (Kotlin) hacia Godot Engine 4 (GDScript), manteniendo soporte para formatos de pantalla vertical y horizontal.
* **Persistencia en la Nube en Tiempo Real:** Integración con **Firebase Firestore (API REST)** para guardado y carga de partidas, inventario y progreso de personajes.
* **Sistema de Progresión y Carreras:** Entrenamiento de estadísticas (escala hasta 1200), sistema de gacha con roster ampliado y competencias escalonadas por categorías (**G3, G2 y G1**).
* **Exhibición Académica:** Proyecto presentado y demostrado en vivo en la **Jornada Académica de la Universidad Autónoma de Occidente (UAdeO)** en Mazatlán, Sinaloa.

---

## Stack Tecnológico

* **Motor de Juego (Remake):** Godot Engine 4.6 (GDScript)
* **Versión Original Móvil:** Android Studio / Kotlin
* **Backend & Base de Datos:** Firebase Firestore (REST API)
* **Diseño de Assets y UI:** Photopea / Aseprite (Sprite Sheets)

---

## Retos Técnicos y Optimizaciones Resueltas

Durante la migración y escalado del proyecto surgieron cuellos de botella de rendimiento en las transiciones hacia las escenas de carrera:

1. **Aislamiento de Fallos y Debugging Sistemático:** Ante caídas de rendimiento en la carga de carrera, se aislaron los módulos de datos (consultas a Firebase Firestore) frente a la carga gráfica en escena, descartando latencia de red y localizando el problema en la decodificación directa de animaciones GIF en tiempo de ejecución.
2. **Instanciación Dinámica y *Sprite Sheets*:** Se desacoplaron las animaciones pesadas de los nodos estáticos de la escena. Se migraron los recursos a hojas de sprites (*sprite sheets*) y se implementó carga dinámica desde archivo mediante código, configurando por script la posición, escala y reproducción bajo demanda. Esto eliminó los tiempos muertos de carga entre menús y carreras.

---

# 🗺️ Roadmap mpv Desuka

Nada de lo presente aquí es seguro de que se realice, son solo ideas.

> English: personal scratchpad, probably outdated. Open an issue (in English is fine) if you want details on anything.

## NUEVO: clips WebM

- Script para crear clips y encodearlos (reducir peso para enviarlos por Discord/Telegram/etc.), adaptado a mpv Desuka.

## Updater

- Updater propio de Desuka que preserve los `.conf` del usuario.
- Pregunta abierta: ¿instalador vs portable? ¿Un único instalador online que descargue de los GitHub según lo que selecciones? ¿Release nativo para Linux (portable o instalador)?

## ModernX

Sync upstream:

- Actualizar a la versión upstream más reciente.

Menús / toasts / tooltips:

- Iconos en el menú.
- Límite de caracteres (o desplazamiento del texto) para pistas con nombres muy largos en tooltips y menús.
- Toasts: animación lateral, mantener vivo el toast al pasar el cursor encima, apilar varios a la vez.
- Guardar presets para los toasts; revisar qué variables del toast y del menú quedan en `modernx.conf` (con comentarios ahí) y cuáles no.
- Corregir: el toast no muestra la barra lateral.

Ajustes desde la interfaz:

- Investigar menú o pantalla para cambiar configuraciones desde la interfaz (ver cómo afecta frente a cambiar ajustes desde la interfaz nativa).

Barras / reproducción:

- Valorar cambiar la barra de progreso por iconos a los lados del reproductor, con sombra lateral.
- ¿Animación para la barra de volumen?
- Automutear al pasar fotogramas (frame-step).

Rendimiento:

- Optimizar las variables locales de `modernx` (el chunk principal está cerca del límite de 200 locales de Lua 5.1).
- Revisar el cambio upstream en la API de thumbnails (¿bordes del thumbnail encima?).

## Quick Subtitle Edit

- Deshacer/rehacer dentro del editor (ojo: `Ctrl+Z` ya arranca el editor, resolver el conflicto en diseño).
- Mensajes en inglés (i18n de las notificaciones).
- Mejorar la compatibilidad en más escenarios.
- Épica aparte: interfaz de subtitulación completa (deshabilitar la interfaz de ModernX y lanzar una interfaz propia con botones y herramientas, en vez de la leyenda de teclas en el OSD).

## Pulido de los .conf

- Limpieza de variables y añadir descripciones.

# Dragon Quest 1 - Ruby Engine 🗡️🛡️

Un clon y motor de juego 100% open-source (código abierto) de la clásica entrega fundacional de los JRPGs: **Dragon Quest 1**. 

Este proyecto está construido íntegramente en **Ruby** utilizando la librería gráfica **Gosu**. El objetivo principal de este repositorio es proporcionar una base arquitectónica robusta, modular y estrictamente Orientada a Objetos (aplicando principios SOLID) que permita a la comunidad estudiar, clonar y expandir el código. Además, el motor incluye herramientas nativas para extraer la base de datos oficial (textos, monstruos, cofres) directamente desde un archivo ROM original de NES.

Repositorio oficial: [https://github.com/elkanika/DQ1_ruby](https://github.com/elkanika/DQ1_ruby)

## 🌟 Características Principales del Motor

*   **Arquitectura basada en Máquina de Estados (State Machine):** El ciclo de juego (Game Loop) no es un código espagueti. Todo está dividido en estados aislados (Título, Mapa, Batalla, Diálogos, Tienda) que se apilan dinámicamente (`push/pop`) permitiendo que los menús se dibujen de forma natural por encima de la exploración.
*   **Movimiento Grid-Based (Cuadrícula):** Sistema de físicas clásico de los RPGs de 8-bits. El personaje se mueve rígidamente baldosa por baldosa (16x16 nativo, escalado x3), con chequeo de colisiones y *culling* de cámara optimizado para asegurar 60 FPS en mapas gigantes.
*   **Sistema de Batalla por Turnos:** Motor matemático fiel que calcula el daño basándose en Fuerza, Agilidad y Defensa. Incluye interfaz de combate, menús anidados, animaciones de *Screen Shake* (temblor al recibir daño) y efectos de color al recibir ataques mágicos.
*   **Emulación de la Memoria RAM (Global Session):** La clase `Session` y `Hero` actúan como la RAM de la NES. Manejan el estado de la partida a través de las mismas direcciones de memoria (HP, MP, Inventario de 8 espacios, Experiencia, Oro y Máscaras de bits para misiones/hechizos aprendidos).
*   **Sistema de Menús e Interacciones:** Implementación 1:1 de los comandos de Alefgard.
    *   **TALK:** Intérprete de texto que parsea macros de la ROM original (`[HERO]`, `[END]`) para dibujar el texto estilo máquina de escribir paginada.
    *   **SPELL & ITEM:** Menús de gestión de curaciones y objetos mágicos dentro y fuera de combate.
    *   **SEARCH:** Sistema interactivo para abrir cofres en coordenadas precisas y recoger Oro o Ítems.
    *   **STAIRS:** Efectos de transición visuales (*Fade Out / Fade In*) al cambiar de zonas.
    *   **STATUS:** Lectura en tiempo real de los atributos del héroe.
*   **Gestor de Audio:** Implementación lista para usar pistas musicales y efectos de sonido nostálgicos en formato `.wav`.
*   **ROM Dumper Integrado (`tools/rom_extractor.rb`):** Un script especial diseñado para leer el archivo binario `Dragon Warrior (USA) (Rev 1).nes`. Lee los offsets hexadecimales para extraer el 100% de los monstruos, los cofres y el guion completo de diálogos del juego hacia archivos `.json` estructurados. ¡También incluye un decodificador RLE (Run-Length Encoding) para parsear el mapa del Overworld!

## 📦 Requisitos

Para correr este proyecto necesitas:
1.  **Ruby** instalado en tu sistema (probado en Ruby 3.x y 4.0.x).
2.  Gema **Gosu** (abstracción de SDL2 y OpenGL).
3.  Gema **Bundler** para gestionar dependencias.

Instalación de dependencias:
```bash
bundle install
```

## 🚀 Cómo Jugar / Ejecutar el Motor

Clona este repositorio y ejecuta el archivo principal desde la raíz del proyecto:

```bash
ruby main.rb
```

**Controles por defecto:**
*   **Flechas direccionales:** Mover al Héroe por el mundo / Navegar por menús.
*   **Espacio, Z, Enter o Return:** Acción principal / Abrir menú de comandos / Avanzar diálogo.
*   **Escape o X:** Cancelar / Retroceder en los menús / Cerrar el juego en la pantalla de título.
*   **F3:** Activar/Desactivar **Modo Debug** (Muestra FPS, Coordenadas del Hero y Cámara).

## 🧪 Pruebas Unitarias (Testing)

Este proyecto utiliza **Minitest** para asegurar la integridad de la lógica del juego. Las pruebas cubren el sistema de Level Up, el motor de texto y los límites del inventario.

Para ejecutar todos los tests:
```bash
ruby test/unit/hero_test.rb
ruby test/unit/text_parser_test.rb
```
(O puedes usar un rake task si se implementa en el futuro).

## 🐞 Depuración (Debugging)

El motor incluye el módulo `DebugManager` para facilitar el desarrollo:
*   Visualización en tiempo real de la posición en la grilla.
*   Seguimiento de la posición de la cámara.
*   Contador de FPS.
*   Integración con la gema `debug` para breakpoints (usa `binding.break` en cualquier parte del código).

## 🛠️ Estructura del Código

El código está limpiamente separado en dos grandes dominios:
*   `lib/engine/`: El "Back-end" del motor. Clases agnósticas y reutilizables (Cámara, Máquina de Estados, Gestor de Assets, Paginador de Textos, Gestor de Audio y Transiciones Visuales).
*   `lib/game/`: La capa "Front-end" y las reglas de negocio de Dragon Quest. Aquí están los Modelos de Datos, los Estados de cada pantalla (Mapa, Batalla, Tienda) y las Entidades físicas (NPC, Player, Chest).

## 💾 Guardar / Cargar Partida
Fiel a la aventura original, la partida no se guarda sola ni hay un "botón Save" en el menú. Debes hablar con el Rey (`TALK` mirando a un NPC de tipo Rey) para que tus hazañas sean grabadas en los pergaminos imperiales, lo cual creará un archivo real `save/adventure_log.json` en tu carpeta local.

## 📜 Licencia

Este proyecto se distribuye bajo la licencia **MIT**. Eres libre de usar, modificar, distribuir y compilar este motor para tus propios proyectos JRPG. Consulta el archivo `LICENSE` para más detalles.

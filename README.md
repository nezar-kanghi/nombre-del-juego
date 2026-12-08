## README EN UN FUTURO, POR AHORA:

## AÑADIDOS DE LA ACTIVIDAD T3.1: CUBO DE LUZ 

**Que es:** un objeto que se recoge y al tocarlo la barra de luz sube

**Como funciona**

- Es un Area2D con una colisión rectangular al rededor del cubo

- **Capas:** la luciérnaga está en la capa 2 y los enemigos en la capa 1. El cubo no está en ninguna capa y su máscara solo detecta la capa 2.
- **Señal:** `body_entered` conectada a `_on_body_entered`. Si el cuerpo tiene add_brightness, le suma luz y borra el cubo.

**Archivos:** scene/player/CuboLuz.tscn y cubo_luz.gd. 

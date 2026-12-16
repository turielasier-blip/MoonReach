# MoonReach | ZÉNIT

Simulador incremental de vuelos suborbitales en español. Probado con Godot 4.7.2 estándar para Windows. No requiere complementos ni recursos externos.

## Primera misión

1. Abre Godot y pulsa Importar. Selecciona el ZIP y elige una carpeta vacía donde instalarlo. También puedes descomprimirlo y seleccionar project.godot.
2. Abre el proyecto y pulsa F5. La escena principal ya está configurada.
3. Pulsa Jugar, A plataforma e Ignición. El vehículo inicial alcanza unos 2,16 km sin intervención.
4. Vuelve al hangar. Con los 631 créditos disponibles tras el primer vuelo, puedes comprar el depósito Metano y el motor Pulso. El motor y el depósito deben mantener el TWR por encima de 1.
5. Observa la previsión de vuelo con máxima potencia. Si aparece fallo estructural, mejora la aviónica, la cofia o reduce potencia durante el ascenso. En Empresa puedes reinvertir en mejoras permanentes.

Arrastra con el botón izquierdo para girar y usa la rueda para acercar. Espacio inicia la ignición en la plataforma. WASD inclina el vehículo. Las flechas arriba y abajo regulan potencia. T alterna entre ×1, ×4, ×16 y ×64. La partida se guarda en user://perfil.bin al comprar y al terminar cada vuelo.

## Escena y desarrollo

Hangar.tscn contiene un Node3D llamado Zenit con GameManager.gd. Para reconstruirla, crea ese nodo raíz, adjunta el script, guarda la escena con el mismo nombre y selecciónala como escena principal. Al ejecutar se añaden Studio, CanvasLayer y dos AudioStreamPlayer. La ventana lógica mide 1440 × 810 con escalado canvas_items.

- Part.gd define el catálogo de recursos y las series de parámetros por nivel.
- Studio.gd crea los cinco anclajes bajo ship, las mallas, la cámara, la iluminación y las instalaciones. Para usar un GLB importa la escena, instánciala bajo el anclaje correspondiente en build y sustituye su bloque de geometría. Mantén el eje Y vertical y la escala en metros.
- Cielo.gdshader dibuja la atmósfera con height_km.
- RocketPhysics.gd integra el vuelo en coordenadas locales. La gravedad y la densidad dependen de la altura. La actitud y el calentamiento son aproximaciones de juego. Alcanzar una altura orbital no implica entrar en órbita. La misión termina en el apogeo, por fallo o a 3.000 km.
- GameManager.gd gestiona economía, menús, persistencia y controles.

Para ejecutar las pruebas desde la raíz usa `godot --headless --script test.gd`. Se utiliza un perfil separado en user://test.bin.


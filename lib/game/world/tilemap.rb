module Game
  module World
    # Gestiona el mapa del mundo.
    class Tilemap
      # Asumiendo tiles originales de 16x16, escalados x3 para verse bien en 800x600
      TILE_SIZE = 48 

      attr_reader :width, :height, :grid

      def initialize(window)
        @window = window
        # Cargamos el mapa overworld completo
        @map_image = Engine::Core::AssetManager.image('assets/NES - Dragon Warrior - Maps - Overworld.png')
        
        # El mapa overworld de DQ1 es de 120x120 tiles.
        @width = 120
        @height = 120
        
        # Generar colisiones estáticas para el mapa Overworld de prueba.
        # En el motor final leeremos los metadatos de la ROM para saber el tipo de terreno real.
        # Por ahora creamos una grilla vacía (0 = caminable) y definimos los bordes como agua/montaña (1 = bloqueado)
        @grid = Array.new(@width) { Array.new(@height, 0) }
        
        # Borde de colisión
        @width.times do |x|
          @grid[x][0] = 1
          @grid[x][@height - 1] = 1
        end
        @height.times do |y|
          @grid[0][y] = 1
          @grid[@width - 1][y] = 1
        end
      end

      # Verifica si una celda de la grilla se puede caminar
      def walkable?(grid_x, grid_y)
        # Fuera de los límites del mapa
        return false if grid_x < 0 || grid_x >= @width || grid_y < 0 || grid_y >= @height
        
        # Tile bloqueado (Montañas, agua, paredes)
        @grid[grid_x][grid_y] == 0
      end

      # Dimensiones lógicas para la cámara
      def pixel_width
        @map_image.width * 3 # Escalado retro x3
      end

      def pixel_height
        @map_image.height * 3 # Escalado retro x3
      end

      # Dibuja el mapa de fondo respetando la posición de la cámara
      def draw(camera)
        # Dibujamos el mapa desplazado negativamente por la posición de la cámara
        # Lo escalamos x3 para que el pixel art se vea del tamaño esperado en un RPG retro
        @map_image.draw(-camera.x, -camera.y, 0, 3.0, 3.0)
      end
    end
  end
end

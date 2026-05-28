module Game
  module Entities
    class Chest
      attr_reader :x, :y, :grid_x, :grid_y, :reward_type, :reward_value
      attr_accessor :opened
      
      TILE_SIZE = Game::World::Tilemap::TILE_SIZE

      def initialize(window, grid_x, grid_y, reward_type, reward_value)
        @window = window
        @grid_x = grid_x
        @grid_y = grid_y
        
        @x = @grid_x * TILE_SIZE
        @y = @grid_y * TILE_SIZE

        @reward_type = reward_type # "item" o "gold"
        @reward_value = reward_value # ID del item (ej. "HERB") o cantidad de oro (ej. 120)
        @opened = false
        
        # Obtenemos el sprite del cofre de la grilla de Tiles del Overworld.
        # En la hoja de sprites original de NES (Tiles.png), el cofre cerrado
        # suele estar por el índice 17, 18, 19 aprox. 
        # Cargar los tiles base (16x16)
        @sprites = Engine::Core::AssetManager.tiles('assets/NES - Dragon Warrior - Miscellaneous - Tiles.png', 16, 16)
        
        # OJO: Índice temporal visual. 19 suele ser el cofre en algunas hojas ripeadas
        @sprite = @sprites[19] || @sprites[0] 
      end

      def draw(camera)
        return if @opened

        screen_x = @x - camera.x
        screen_y = @y - camera.y

        @sprite.draw(screen_x, screen_y, 0.5, 3.0, 3.0) if @sprite
      end
    end
  end
end

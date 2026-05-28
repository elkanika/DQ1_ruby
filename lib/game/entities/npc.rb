module Game
  module Entities
    # Representa un Non-Playable Character
    class NPC
      attr_reader :x, :y, :grid_x, :grid_y, :dialogue, :npc_type
      
      TILE_SIZE = Game::World::Tilemap::TILE_SIZE

      # sprite_index puede basarse en el RAM map para distinguir Old Man, King, Guard, etc.
      def initialize(window, start_grid_x, start_grid_y, sprite_index, dialogue, npc_type = :normal)
        @window = window
        @grid_x = start_grid_x
        @grid_y = start_grid_y
        @npc_type = npc_type # :normal, :king, :merchant
        
        @x = @grid_x * TILE_SIZE
        @y = @grid_y * TILE_SIZE

        @dialogue = dialogue
        
        @sprites = Engine::Core::AssetManager.tiles('assets/NES - Dragon Warrior - Characters - Characters (USA).png', 16, 16)
        @sprite = @sprites[sprite_index] || @sprites[0]
      end

      def draw(camera)
        screen_x = @x - camera.x
        screen_y = @y - camera.y

        # Dibujar por encima del mapa (Z: 1)
        @sprite.draw(screen_x, screen_y, 1, 3.0, 3.0)
      end
    end
  end
end

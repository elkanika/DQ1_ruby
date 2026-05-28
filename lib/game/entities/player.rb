module Game
  module Entities
    # Representa al jugador (El Héroe de Dragon Quest)
    class Player
      attr_accessor :x, :y, :grid_x, :grid_y, :facing, :moving, :on_step
      
      # Tamaño real de la grilla en nuestro motor (48x48)
      TILE_SIZE = Game::World::Tilemap::TILE_SIZE
      MOVE_SPEED = 4

      def initialize(window, start_grid_x, start_grid_y, tilemap)
        @window = window
        @tilemap = tilemap
        @grid_x = start_grid_x
        @grid_y = start_grid_y
        
        # Posición real en píxeles (basada en el grid de 48px)
        @x = @grid_x * TILE_SIZE
        @y = @grid_y * TILE_SIZE

        # Orientación: :up, :down, :left, :right
        @facing = :down
        @moving = false

        @target_x = @x
        @target_y = @y
        @on_step = nil

        @sprites = Engine::Core::AssetManager.tiles('assets/NES - Dragon Warrior - Characters - Characters (USA).png', 16, 16)
        
        base_index = 20
        @animations = {
          down:  [@sprites[base_index + 0], @sprites[base_index + 1]],
          left:  [@sprites[base_index + 2], @sprites[base_index + 3]],
          up:    [@sprites[base_index + 4], @sprites[base_index + 5]],
          right: [@sprites[base_index + 6], @sprites[base_index + 7]]
        }
      end

      def update
        if @moving
          move_towards_target
        else
          handle_input
        end
      end

      def handle_input
        target_grid_x = @grid_x
        target_grid_y = @grid_y
        moved = false
        
        if Gosu.button_down?(Gosu::KB_UP)
          target_grid_y -= 1
          @facing = :up
          moved = true
        elsif Gosu.button_down?(Gosu::KB_DOWN)
          target_grid_y += 1
          @facing = :down
          moved = true
        elsif Gosu.button_down?(Gosu::KB_LEFT)
          target_grid_x -= 1
          @facing = :left
          moved = true
        elsif Gosu.button_down?(Gosu::KB_RIGHT)
          target_grid_x += 1
          @facing = :right
          moved = true
        end

        if moved
          # Colisión
          if @tilemap.walkable?(target_grid_x, target_grid_y)
            @grid_x = target_grid_x
            @grid_y = target_grid_y
            @target_x = @grid_x * TILE_SIZE
            @target_y = @grid_y * TILE_SIZE
            @moving = true
          else
            # Sonido de colisión (bump)
          end
        end
      end

      def move_towards_target
        dx = @target_x - @x
        dy = @target_y - @y
        
        if dx.abs <= MOVE_SPEED && dy.abs <= MOVE_SPEED
          @x = @target_x
          @y = @target_y
          @moving = false
          
          # Disparar evento de paso (Random Encounters, venenos, etc.)
          @on_step.call if @on_step
        else
          @x += MOVE_SPEED if dx > 0
          @x -= MOVE_SPEED if dx < 0
          @y += MOVE_SPEED if dy > 0
          @y -= MOVE_SPEED if dy < 0
        end
      end

      def draw(camera)
        frame_index = if @moving
                        (Gosu.milliseconds / 200) % 2
                      else
                        0
                      end

        current_sprite = @animations[@facing][frame_index]

        screen_x = @x - camera.x
        screen_y = @y - camera.y

        current_sprite.draw(screen_x, screen_y, 1, 3.0, 3.0) if current_sprite
      end
    end
  end
end
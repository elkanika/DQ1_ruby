module Engine
  module Core
    # Herramientas de depuración para visualizar el estado interno del motor
    class DebugManager
      @enabled = false
      @font = nil

      def self.toggle
        @enabled = !@enabled
        puts "Debug Mode: #{@enabled ? 'ON' : 'OFF'}"
      end

      def self.enabled?
        @enabled
      end

      def self.draw(window, player, camera)
        return unless @enabled
        
        @font ||= Gosu::Font.new(window, Gosu.default_font_name, 18)
        
        # Overlay de información técnica
        Gosu.draw_rect(0, 0, 220, 100, Gosu::Color.argb(0xaa_000000), 100)
        @font.draw_text("DEBUG MODE", 10, 5, 101, 1.0, 1.0, Gosu::Color::YELLOW)
        @font.draw_text("FPS: #{Gosu.fps}", 10, 25, 101, 1.0, 1.0, Gosu::Color::WHITE)
        @font.draw_text("Grid Pos: #{player.grid_x}, #{player.grid_y}", 10, 45, 101, 1.0, 1.0, Gosu::Color::WHITE)
        @font.draw_text("Cam Pos: #{camera.x.to_i}, #{camera.y.to_i}", 10, 65, 101, 1.0, 1.0, Gosu::Color::WHITE)

        # Dibujar hitboxes y grid (opcional, pesado si el mapa es muy grande)
        # Aquí podríamos dibujar líneas verdes sobre las baldosas caminables
      end
    end
  end
end

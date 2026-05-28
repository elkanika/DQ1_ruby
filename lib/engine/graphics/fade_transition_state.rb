module Engine
  module Graphics
    # Estado utilitario para hacer transiciones visuales (Fade Out / Fade In)
    class FadeTransitionState < Engine::GameState
      def initialize(window, state_manager, next_state, speed = 5)
        super(window, state_manager)
        @next_state = next_state
        @speed = speed
        @alpha = 0
        @fading_out = true
      end

      def update
        if @fading_out
          @alpha += @speed
          if @alpha >= 255
            @alpha = 255
            @fading_out = false
            
            # Cambiamos el estado de fondo
            # Reemplazamos el estado de exploración original por el nuevo
            @state_manager.pop # Sacamos esta transición
            @state_manager.pop # Sacamos el estado anterior (Mapa/Batalla)
            @state_manager.push(@next_state) # Metemos el nuevo mapa
            @state_manager.push(self) # Nos volvemos a poner arriba para el Fade In
          end
        else
          @alpha -= @speed
          if @alpha <= 0
            @state_manager.pop # Terminó el fade in, destruimos esta transición
          end
        end
      end

      def draw
        # Dibujamos un rectángulo negro que cubre toda la pantalla con opacidad variable
        c = Gosu::Color.new(@alpha, 0, 0, 0)
        Gosu.draw_rect(0, 0, @window.width, @window.height, c, 100)
      end
      
      def button_down(id)
        # Bloquea todos los inputs durante la transición
      end
    end
  end
end

module Game
  module States
    class TitleScreenState < Engine::GameState
      def initialize(window, state_manager)
        super
        @prompt_font = Gosu::Font.new(window, Gosu.default_font_name, 30)
        
        # La imagen es un spritesheet de 636x481 con 6 pantallas (3 columnas x 2 filas)
        # Cada frame mide aproximadamente 212x240 píxeles.
        @title_frames = Engine::Core::AssetManager.tiles('assets/NES - Dragon Warrior - Miscellaneous - Title Screen (USA & JPN).png', 212, 240)
        
        # Usamos el primer frame como título principal
        @title_image = @title_frames[0]
      end

      def enter
        # Reproducir el tema de título (usamos el archivo 1 como asunción de Title Fanfare)
        Engine::Core::AudioManager.play_bgm('assets/Dragon Warrior [Dragon Quest] SFX (1).wav')
      end

      def leave
        Engine::Core::AudioManager.stop_bgm
      end

      def draw
        # Escalar la imagen de 212x240 a aproximadamente 800x600
        scale_x = @window.width.to_f / @title_image.width
        scale_y = @window.height.to_f / @title_image.height
        
        scale = [scale_x, scale_y].min
        
        # Calcular márgenes para centrar
        x = (@window.width - (@title_image.width * scale)) / 2
        y = (@window.height - (@title_image.height * scale)) / 2

        @title_image.draw(x, y, 0, scale, scale)
        
        # Parpadeo simple para el prompt
        if (Gosu.milliseconds / 500) % 2 == 0
          @prompt_font.draw_text("Press ENTER to start", 270, 500, 1, 1.0, 1.0, Gosu::Color::YELLOW)
        end
      end

      def button_down(id)
        if id == Gosu::KB_RETURN || id == Gosu::KB_ENTER
          # Transición al mapa
          @state_manager.switch(MapExplorationState.new(@window, @state_manager))
        elsif id == Gosu::KB_ESCAPE
          # Salir del juego
          @window.close
        end
      end
    end
  end
end

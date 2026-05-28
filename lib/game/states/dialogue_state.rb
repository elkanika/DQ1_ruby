module Game
  module States
    class DialogueState < Engine::GameState
      def initialize(window, state_manager, text, context = {})
        super(window, state_manager)
        @font = Gosu::Font.new(window, Gosu.default_font_name, 25)
        
        # 1. Parsear macros estáticos ([HERO], [VAR1], etc.)
        parsed_text = Game::Core::TextParser.parse_static(text, context)
        
        # 2. Paginador (simula el comando [END] y límite de líneas de la NES)
        @pages = Game::Core::TextParser.paginate(parsed_text)
        
        @current_page_index = 0
      end
      
      def draw
        # Dibujamos ventana de Diálogo al estilo DQ (centrada abajo)
        Gosu.draw_rect(100, 350, 600, 150, Gosu::Color.argb(0xff_ffffff), 20) # Borde
        Gosu.draw_rect(105, 355, 590, 140, Gosu::Color.argb(0xff_000000), 21) # Relleno
        
        # Imprimir la página actual (hasta 4 líneas)
        current_page = @pages[@current_page_index] || []
        current_page.each_with_index do |line, i|
          @font.draw_text(line, 120, 370 + (i * 30), 22, 1.0, 1.0, Gosu::Color::WHITE)
        end

        # Prompt de continuación (flechita parpadeante estilo NES)
        if (Gosu.milliseconds / 500) % 2 == 0
          prompt_char = @current_page_index < @pages.size - 1 ? "▼" : "■"
          @font.draw_text(prompt_char, 660, 450, 22, 1.0, 1.0, Gosu::Color::YELLOW)
        end
      end
      
      def button_down(id)
        if id == Gosu::KB_ENTER || id == Gosu::KB_RETURN || id == Gosu::KB_SPACE || id == Gosu::KB_Z
          @current_page_index += 1
          
          # Si ya no hay más páginas, cerramos la caja de texto
          if @current_page_index >= @pages.size
            @state_manager.pop
          end
        end
      end
    end
  end
end

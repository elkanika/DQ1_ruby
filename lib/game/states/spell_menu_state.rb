module Game
  module States
    class SpellMenuState < Engine::GameState
      def initialize(window, state_manager, context_state = nil)
        super(window, state_manager)
        @font = Gosu::Font.new(window, Gosu.default_font_name, 30)
        @hero = Game::Core::Session.hero
        
        # El contexto puede ser BattleState o MapExplorationState
        @context_state = context_state
        @options = @hero.known_spells
        @cursor_index = 0
      end
      
      def draw
        # Borde blanco
        Gosu.draw_rect(300, 150, 200, 280, Gosu::Color.argb(0xff_ffffff), 15) 
        # Fondo negro
        Gosu.draw_rect(304, 154, 192, 272, Gosu::Color.argb(0xff_000000), 16) 
        
        if @options.empty?
          @font.draw_text("No spells", 330, 170, 17, 1.0, 1.0, Gosu::Color::WHITE)
        else
          @options.each_with_index do |spell, i|
            y_pos = 170 + (i * 40)
            color = @hero.mp >= spell.mp_cost ? Gosu::Color::WHITE : Gosu::Color::GRAY
            @font.draw_text(spell.name, 350, y_pos, 17, 1.0, 1.0, color)
          end

          # Cursor
          cursor_y = 170 + (@cursor_index * 40)
          @font.draw_text(">", 320, cursor_y, 17, 1.0, 1.0, Gosu::Color::WHITE)
        end
      end
      
      def button_down(id)
        if id == Gosu::KB_UP
          @cursor_index = (@cursor_index - 1) % @options.size unless @options.empty?
        elsif id == Gosu::KB_DOWN
          @cursor_index = (@cursor_index + 1) % @options.size unless @options.empty?
        elsif id == Gosu::KB_ESCAPE || id == Gosu::KB_X
          # Cancelar y volver al estado anterior
          @state_manager.pop
        elsif id == Gosu::KB_Z || id == Gosu::KB_SPACE || id == Gosu::KB_RETURN
          return if @options.empty?
          
          spell = @options[@cursor_index]
          if @hero.mp >= spell.mp_cost
            @hero.mp -= spell.mp_cost
            
            # Ejecutar lógica del hechizo
            if @context_state.is_a?(Game::States::BattleState)
              @context_state.cast_spell(spell)
            else
              # Fuera de batalla
              if spell.type == "healing"
                @hero.hp = [@hero.hp + spell.power, @hero.max_hp].min
                # Mostraríamos un diálogo, pero para abreviar lo imprimimos y sonamos un SFX
                puts "Casted #{spell.name}. HP is now #{@hero.hp}."
              else
                puts "Cannot cast #{spell.name} here."
              end
            end
            @state_manager.pop
          else
            puts "Not enough MP!"
            # Podríamos añadir un sonido de error aquí
          end
        end
      end
    end
  end
end

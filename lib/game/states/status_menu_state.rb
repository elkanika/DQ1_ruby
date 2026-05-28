module Game
  module States
    class StatusMenuState < Engine::GameState
      def initialize(window, state_manager)
        super(window, state_manager)
        @font_lg = Gosu::Font.new(window, Gosu.default_font_name, 30)
        @font_md = Gosu::Font.new(window, Gosu.default_font_name, 22)
        @hero = Game::Core::Session.hero
      end
      
      def draw
        # Dibujamos ventana de Status al estilo clásico, ocupando la derecha o el centro
        Gosu.draw_rect(100, 50, 600, 450, Gosu::Color.argb(0xff_ffffff), 20) # Borde
        Gosu.draw_rect(105, 55, 590, 440, Gosu::Color.argb(0xff_000000), 21) # Relleno
        
        # Título
        @font_lg.draw_text("STATUS", 350, 70, 22, 1.0, 1.0, Gosu::Color::WHITE)

        # Columna 1: Stats
        col1_x = 130
        @font_md.draw_text("NAME:  Loto", col1_x, 120, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("LV:    #{@hero.level}", col1_x, 160, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("HP:    #{@hero.hp} / #{@hero.max_hp}", col1_x, 200, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("MP:    #{@hero.mp} / #{@hero.max_mp}", col1_x, 240, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("G:     #{@hero.gold}", col1_x, 280, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("E:     #{@hero.experience}", col1_x, 320, 22, 1.0, 1.0, Gosu::Color::WHITE)

        # Columna 2: Atributos y Equipo
        col2_x = 400
        @font_md.draw_text("STR:   #{@hero.strength}", col2_x, 120, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("AGI:   #{@hero.agility}", col2_x, 160, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("ATK:   #{@hero.attack}", col2_x, 200, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("DEF:   #{@hero.defense}", col2_x, 240, 22, 1.0, 1.0, Gosu::Color::WHITE)
        
        @font_md.draw_text("W: #{@hero.weapon}", col2_x, 320, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("A: #{@hero.armor}", col2_x, 360, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("S: #{@hero.shield}", col2_x, 400, 22, 1.0, 1.0, Gosu::Color::WHITE)
      end
      
      def button_down(id)
        if id == Gosu::KB_ESCAPE || id == Gosu::KB_X || id == Gosu::KB_RETURN || id == Gosu::KB_Z
          # Volver al menú principal
          @state_manager.pop
        end
      end
    end
  end
end

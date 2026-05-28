module Game
  module States
    class BattleState < Engine::GameState
      def initialize(window, state_manager, monster)
        super(window, state_manager)
        @monster = monster
        @hero = Game::Core::Session.hero
        @font_lg = Gosu::Font.new(window, Gosu.default_font_name, 35)
        @font_md = Gosu::Font.new(window, Gosu.default_font_name, 25)
        
        @phase = :intro
        @messages = ["A #{@monster.name} draws near!"]
        
        @options = ["FIGHT", "RUN", "SPELL", "ITEM"]
        @cursor_index = 0
        
        @monster_shake_x = 0
        @shake_timer = 0
      end
      
      def enter
        puts "¡Batalla iniciada contra #{@monster.name}!"
        Engine::Core::AudioManager.play_bgm('assets/Dragon Warrior [Dragon Quest] SFX (14).wav') # BGM de Batalla
      end

      def calculate_hero_damage
        base_dmg = (@hero.attack - (@monster.agility / 2)) / 2
        base_dmg = 1 if base_dmg < 1
        base_dmg + rand(0..2)
      end

      def calculate_monster_damage
        base_dmg = (@monster.strength - (@hero.defense / 2)) / 2
        base_dmg = 0 if base_dmg < 0
        base_dmg + rand(0..2)
      end

      def queue_message(msg)
        @messages.concat(msg.is_a?(Array) ? msg : [msg])
      end

      def advance_turn_to_monster
        @phase = :hero_attack
      end
      
      def update
        if @shake_timer > 0
          @monster_shake_x = rand(-10..10)
          @shake_timer -= 1
        else
          @monster_shake_x = 0
        end
      end

      def draw
        Gosu.draw_rect(0, 0, @window.width, @window.height, Gosu::Color::BLACK, 10)
        
        # Animación de temblor del monstruo (placeholder gráfico)
        color = @shake_timer > 0 ? Gosu::Color::RED : Gosu::Color::WHITE
        # Dibujamos un cuadro grande representando al monstruo
        Gosu.draw_rect(350 + @monster_shake_x, 220, 100, 100, color, 11)
        
        # Ventana de Stats del Héroe
        Gosu.draw_rect(50, 50, 200, 150, Gosu::Color.argb(0xff_ffffff), 11)
        Gosu.draw_rect(55, 55, 190, 140, Gosu::Color.argb(0xff_000000), 12)
        @font_md.draw_text("NAME: Loto", 70, 70, 13, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("HP:   #{@hero.hp}", 70, 110, 13, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("MP:   #{@hero.mp}", 70, 140, 13, 1.0, 1.0, Gosu::Color::WHITE)

        # Ventana de Mensajes/Enemigo
        Gosu.draw_rect(280, 50, @window.width - 330, 150, Gosu::Color.argb(0xff_ffffff), 11) 
        Gosu.draw_rect(285, 55, @window.width - 340, 140, Gosu::Color.argb(0xff_000000), 12) 

        @font_md.draw_text(@messages.first || "", 300, 80, 13, 1.0, 1.0, Gosu::Color::WHITE)
        
        if @phase == :select_command
          Gosu.draw_rect(50, 400, 300, 150, Gosu::Color.argb(0xff_ffffff), 11)
          Gosu.draw_rect(55, 405, 290, 140, Gosu::Color.argb(0xff_000000), 12)
          
          @options.each_with_index do |opt, i|
            x_pos = 80 + (i % 2) * 120
            y_pos = 420 + (i / 2) * 40
            @font_md.draw_text(opt, x_pos, y_pos, 13, 1.0, 1.0, Gosu::Color::WHITE)
          end
          
          cursor_x = 60 + (@cursor_index % 2) * 120
          cursor_y = 420 + (@cursor_index / 2) * 40
          @font_md.draw_text(">", cursor_x, cursor_y, 13, 1.0, 1.0, Gosu::Color::WHITE)
        else
          if (Gosu.milliseconds / 500) % 2 == 0
            @font_md.draw_text("▼", 730, 160, 13, 1.0, 1.0, Gosu::Color::YELLOW)
          end
        end
      end
      
      def button_down(id)
        if @messages.size > 1 && accept_input?(id)
          @messages.shift
          if @messages.size == 1 && [:victory, :run].include?(@phase)
            Engine::Core::AudioManager.play_bgm('assets/Dragon Warrior [Dragon Quest] SFX (5).wav')
            @state_manager.pop
          end
          return
        end

        case @phase
        when :intro
          if accept_input?(id)
            @phase = :select_command
            @messages = ["Command?"]
          end
          
        when :select_command
          if id == Gosu::KB_UP || id == Gosu::KB_DOWN
            @cursor_index = (@cursor_index + 2) % 4
          elsif id == Gosu::KB_LEFT || id == Gosu::KB_RIGHT
            row_start = (@cursor_index / 2) * 2
            @cursor_index = row_start + (@cursor_index % 2 == 0 ? 1 : 0)
          elsif accept_input?(id)
            execute_command(@options[@cursor_index])
          end

        when :hero_attack
          if accept_input?(id)
            if @monster.current_hp <= 0
              @phase = :victory
              @hero.gold += @monster.gold
              queue_message("Thou hast done well in defeating the #{@monster.name}.")
              exp_messages = @hero.gain_exp(@monster.experience)
              queue_message(exp_messages)
              queue_message("Thy Gold increases by #{@monster.gold}.")
              @messages.shift
            else
              @phase = :monster_attack
              dmg = calculate_monster_damage
              @hero.hp -= dmg
              @messages = ["The #{@monster.name} attacks!\nThy takes #{dmg} damage."]
            end
          end
          
        when :monster_attack
          if accept_input?(id)
            if @hero.hp <= 0
              @phase = :defeat
              @messages = ["Thou art dead."]
            else
              @phase = :select_command
              @messages = ["Command?"]
            end
          end

        when :victory, :run
          if accept_input?(id)
            Engine::Core::AudioManager.play_bgm('assets/Dragon Warrior [Dragon Quest] SFX (5).wav')
            @state_manager.pop
          end
          
        when :defeat
          if accept_input?(id)
            @state_manager.switch(TitleScreenState.new(@window, @state_manager))
          end
        end
      end

      def execute_command(cmd)
        if cmd == "FIGHT"
          dmg = calculate_hero_damage
          @monster.current_hp -= dmg
          @shake_timer = 20 # Activar animación de temblor por 20 frames
          Engine::Core::AudioManager.play_sfx('assets/Dragon Warrior [Dragon Quest] SFX (8).wav') # Sonido ataque
          
          @phase = :hero_attack
          @messages = ["Loto attacks!\nThe #{@monster.name} takes #{dmg} damage."]
        elsif cmd == "RUN"
          @phase = :run
          @messages = ["Loto runs away!"]
        elsif cmd == "SPELL"
          if @hero.known_spells.empty?
            @messages = ["Thou hast not yet learned any spells.\nCommand?"]
          else
            @state_manager.push(SpellMenuState.new(@window, @state_manager, self))
          end
        elsif cmd == "ITEM"
          if @hero.inventory.empty?
            @messages = ["Thou hast no items.\nCommand?"]
          else
            @state_manager.push(ItemMenuState.new(@window, @state_manager, self))
          end
        else
          @messages = ["#{cmd} not implemented yet.\nCommand?"]
        end
      end

      def cast_spell(spell)
        Engine::Core::AudioManager.play_sfx('assets/Dragon Warrior [Dragon Quest] SFX (11).wav') # Sonido de magia
        if spell.id == "HEAL"
          @hero.hp = [@hero.hp + spell.power, @hero.max_hp].min
          advance_turn_to_monster
          @messages = ["Loto casts HEAL!\nThy HP is restored by #{spell.power}."]
        elsif spell.id == "HURT"
          @monster.current_hp -= spell.power
          @shake_timer = 30 # Temblor mágico más largo
          advance_turn_to_monster
          @messages = ["Loto casts HURT!\nThe #{@monster.name} takes #{spell.power} damage."]
        else
          @messages = ["#{spell.name} cast!\nBut nothing happened..."]
        end
      end

      def accept_input?(id)
        id == Gosu::KB_ENTER || id == Gosu::KB_RETURN || id == Gosu::KB_SPACE || id == Gosu::KB_Z
      end
    end
  end
end

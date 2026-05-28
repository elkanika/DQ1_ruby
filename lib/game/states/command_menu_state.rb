module Game
  module States
    class CommandMenuState < Engine::GameState
      def initialize(window, state_manager, map_state = nil)
        super(window, state_manager)
        @font = Gosu::Font.new(window, Gosu.default_font_name, 30)
        @map_state = map_state
        @options = ["TALK", "SPELL", "STATUS", "ITEM", "STAIRS", "SEARCH"]
        @cursor_index = 0
      end
      
      def draw
        Gosu.draw_rect(50, 50, 200, 280, Gosu::Color.argb(0xff_ffffff), 10) 
        Gosu.draw_rect(54, 54, 192, 272, Gosu::Color.argb(0xff_000000), 11) 
        
        @options.each_with_index do |opt, i|
          y_pos = 70 + (i * 40)
          @font.draw_text(opt, 90, y_pos, 12, 1.0, 1.0, Gosu::Color::WHITE)
        end

        cursor_y = 70 + (@cursor_index * 40)
        @font.draw_text(">", 65, cursor_y, 12, 1.0, 1.0, Gosu::Color::WHITE)
      end
      
      def button_down(id)
        if id == Gosu::KB_UP
          @cursor_index = (@cursor_index - 1) % @options.size
        elsif id == Gosu::KB_DOWN
          @cursor_index = (@cursor_index + 1) % @options.size
        elsif id == Gosu::KB_ESCAPE || id == Gosu::KB_X
          @state_manager.pop
        elsif id == Gosu::KB_Z || id == Gosu::KB_SPACE || id == Gosu::KB_RETURN
          selected_option = @options[@cursor_index]
          
          # Cerramos el menú
          @state_manager.pop
          
          if selected_option == "STATUS"
            @state_manager.push(StatusMenuState.new(@window, @state_manager))
          elsif selected_option == "SPELL"
            @state_manager.push(SpellMenuState.new(@window, @state_manager, @map_state))
          elsif selected_option == "ITEM"
            @state_manager.push(ItemMenuState.new(@window, @state_manager, @map_state))
          elsif selected_option == "TALK"
            handle_talk
          elsif selected_option == "SEARCH"
            handle_search
          elsif selected_option == "STAIRS"
            # Simulamos el uso de escaleras (Warp) con un fundido a negro
            Engine::Core::AudioManager.play_sfx('assets/Dragon Warrior [Dragon Quest] SFX (4).wav') # SFX escaleras
            
            # Instanciamos el nuevo mapa (Por ahora recargamos el actual como prueba)
            new_map = MapExplorationState.new(@window, @state_manager)
            
            # Iniciamos la transición
            fade_state = Engine::Graphics::FadeTransitionState.new(@window, @state_manager, new_map)
            @state_manager.push(fade_state)
          else
            msg = "Opción #{selected_option} no implementada."
            @state_manager.push(DialogueState.new(@window, @state_manager, msg))
          end
        end
      end

      def handle_search
        return unless @map_state

        player = @map_state.player
        chest = @map_state.chests.find { |c| c.grid_x == player.grid_x && c.grid_y == player.grid_y && !c.opened }

        if chest
          chest.opened = true
          hero = Game::Core::Session.hero
          if chest.reward_type == "gold"
            hero.gold += chest.reward_value
            @state_manager.push(DialogueState.new(@window, @state_manager, "[HERO] discovers #{chest.reward_value} Gold!"))
          elsif chest.reward_type == "item"
            item = Game::Core::Database.get_item(chest.reward_value)
            if hero.add_item(item.id)
              @state_manager.push(DialogueState.new(@window, @state_manager, "[HERO] discovers the #{item.name}!"))
            else
              chest.opened = false # No se puede llevar, se vuelve a cerrar
              @state_manager.push(DialogueState.new(@window, @state_manager, "Thou canst not carry anymore!"))
            end
          end
        else
          @state_manager.push(DialogueState.new(@window, @state_manager, "[HERO] searches the ground...\nBut there is nothing here."))
        end
      end

      def handle_talk
        return unless @map_state

        player = @map_state.player
        target_x = player.grid_x
        target_y = player.grid_y

        case player.facing
        when :up then target_y -= 1
        when :down then target_y += 1
        when :left then target_x -= 1
        when :right then target_x += 1
        end

        npc = @map_state.npcs.find { |n| n.grid_x == target_x && n.grid_y == target_y }

        if npc
          # Interacciones especiales
          if npc.npc_type == :king
            Game::Core::Session.save_game
            @state_manager.push(DialogueState.new(@window, @state_manager, npc.dialogue))
          elsif npc.npc_type == :merchant
            # Empuja el diálogo inicial, y luego la tienda
            @state_manager.push(ShopMenuState.new(@window, @state_manager, ["HERB", "TORCH", "WINGS"]))
            @state_manager.push(DialogueState.new(@window, @state_manager, npc.dialogue))
          else
            @state_manager.push(DialogueState.new(@window, @state_manager, npc.dialogue))
          end
        else
          @state_manager.push(DialogueState.new(@window, @state_manager, "There is no one there."))
        end
      end
    end
  end
end

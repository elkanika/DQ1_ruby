module Game
  module States
    class ItemMenuState < Engine::GameState
      def initialize(window, state_manager, context_state = nil)
        super(window, state_manager)
        @font = Gosu::Font.new(window, Gosu.default_font_name, 30)
        @hero = Game::Core::Session.hero
        @context_state = context_state
        @options = @hero.inventory.map { |item_id| Game::Core::Database.get_item(item_id) }.compact
        @cursor_index = 0
      end
      
      def draw
        Gosu.draw_rect(300, 150, 250, 360, Gosu::Color.argb(0xff_ffffff), 15) 
        Gosu.draw_rect(304, 154, 242, 352, Gosu::Color.argb(0xff_000000), 16) 
        
        if @options.empty?
          @font.draw_text("Nothing", 350, 170, 17, 1.0, 1.0, Gosu::Color::WHITE)
        else
          @options.each_with_index do |item, i|
            y_pos = 170 + (i * 40)
            @font.draw_text(item.name, 350, y_pos, 17, 1.0, 1.0, Gosu::Color::WHITE)
          end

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
          @state_manager.pop
        elsif id == Gosu::KB_Z || id == Gosu::KB_SPACE || id == Gosu::KB_RETURN
          return if @options.empty?
          
          item = @options[@cursor_index]
          use_item(item)
          @state_manager.pop
        end
      end

      def use_item(item)
        if item.type == "consumable" && item.effect == "heal"
          @hero.hp = [@hero.hp + item.power, @hero.max_hp].min
          # Quitamos el ítem del inventario (remueve el primer ID que coincida)
          @hero.inventory.delete_at(@hero.inventory.index(item.id))
          
          if @context_state.is_a?(Game::States::BattleState)
            @context_state.queue_message("Loto uses the #{item.name}!\nThy HP is restored.")
            @context_state.advance_turn_to_monster
          else
            puts "Loto uses the #{item.name}. HP is now #{@hero.hp}."
          end
        else
          msg = "Cannot use #{item.name} here."
          if @context_state.is_a?(Game::States::BattleState)
            @context_state.queue_message(msg)
          else
            puts msg
          end
        end
      end
    end
  end
end

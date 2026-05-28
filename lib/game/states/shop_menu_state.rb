module Game
  module States
    class ShopMenuState < Engine::GameState
      def initialize(window, state_manager, inventory_to_sell)
        super(window, state_manager)
        @font_lg = Gosu::Font.new(window, Gosu.default_font_name, 30)
        @font_md = Gosu::Font.new(window, Gosu.default_font_name, 20)
        @hero = Game::Core::Session.hero
        
        # Convertimos los IDs pasados en objetos Item reales
        @options = inventory_to_sell.map { |item_id| Game::Core::Database.get_item(item_id) }.compact
        @cursor_index = 0
      end
      
      def draw
        # Dibujamos ventana de Tienda a la derecha
        Gosu.draw_rect(450, 50, 300, 360, Gosu::Color.argb(0xff_ffffff), 20) 
        Gosu.draw_rect(455, 55, 290, 350, Gosu::Color.argb(0xff_000000), 21) 
        
        @font_lg.draw_text("SHOP", 550, 70, 22, 1.0, 1.0, Gosu::Color::WHITE)
        @font_md.draw_text("Gold: #{@hero.gold} G", 480, 110, 22, 1.0, 1.0, Gosu::Color::YELLOW)

        if @options.empty?
          @font_md.draw_text("Sold out!", 480, 160, 22, 1.0, 1.0, Gosu::Color::WHITE)
        else
          @options.each_with_index do |item, i|
            y_pos = 160 + (i * 40)
            color = @hero.gold >= item.price ? Gosu::Color::WHITE : Gosu::Color::GRAY
            @font_md.draw_text(item.name, 500, y_pos, 22, 1.0, 1.0, color)
            @font_md.draw_text("#{item.price} G", 660, y_pos, 22, 1.0, 1.0, color)
          end

          cursor_y = 160 + (@cursor_index * 40)
          @font_md.draw_text(">", 475, cursor_y, 22, 1.0, 1.0, Gosu::Color::WHITE)
        end
      end
      
      def button_down(id)
        if id == Gosu::KB_UP
          @cursor_index = (@cursor_index - 1) % @options.size unless @options.empty?
        elsif id == Gosu::KB_DOWN
          @cursor_index = (@cursor_index + 1) % @options.size unless @options.empty?
        elsif id == Gosu::KB_ESCAPE || id == Gosu::KB_X
          # Salir de la tienda
          @state_manager.pop
        elsif id == Gosu::KB_Z || id == Gosu::KB_SPACE || id == Gosu::KB_RETURN
          return if @options.empty?
          
          item = @options[@cursor_index]
          if @hero.gold >= item.price
            if @hero.add_item(item.id)
              @hero.gold -= item.price
              # SFX de compra opcional
              puts "Bought #{item.name}!"
            else
              # Inventario lleno
              puts "Thou canst not carry anymore!"
            end
          else
            puts "Thou hast not enough gold!"
          end
        end
      end
    end
  end
end

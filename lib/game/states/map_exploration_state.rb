module Game
  module States
    class MapExplorationState < Engine::GameState
      attr_reader :player, :npcs, :chests

      def initialize(window, state_manager)
        super(window, state_manager)
        @font = Gosu::Font.new(window, Gosu.default_font_name, 20)
        @camera = Engine::Graphics::Camera.new(0, 0)
        @tilemap = Game::World::Tilemap.new(window)
        
        @player = Game::Entities::Player.new(window, 10, 10, @tilemap)
        @player.on_step = -> { check_random_encounter }

        # NPCs
        dialogue_king = "I am King Lorik.\nI have recorded thy deeds upon the Imperial Scrolls of Honor.\n[END]\nFarewell, [HERO]!"
        dialogue_merchant = "Welcome to my shop.\nWouldst thou like to buy something?"
        
        @npcs = [
          Game::Entities::NPC.new(window, 10, 8, 4, dialogue_king, :king),
          Game::Entities::NPC.new(window, 12, 10, 6, dialogue_merchant, :merchant)
        ]

        # Cofres ($02 = Herb, $04 = Torch, $0E = Gold ~107)
        @chests = [
          Game::Entities::Chest.new(window, 10, 11, "item", "HERB"),
          Game::Entities::Chest.new(window, 11, 11, "gold", 120),
          Game::Entities::Chest.new(window, 12, 11, "item", "TORCH")
        ]
      end

      def enter
        puts "Iniciando sistema de exploración de mapa (Grid-Based)..."
        Engine::Core::AudioManager.play_bgm('assets/Dragon Warrior [Dragon Quest] SFX (5).wav')
      end

      def check_random_encounter
        if rand(100) < 10
          monster = Game::Core::Database.get_monster(rand(1..3)).clone_for_battle
          @state_manager.push(BattleState.new(@window, @state_manager, monster))
        end
      end

      def update
        @player.update

        target_cam_x = @player.x - (@window.width / 2) + (Game::World::Tilemap::TILE_SIZE / 2)
        target_cam_y = @player.y - (@window.height / 2) + (Game::World::Tilemap::TILE_SIZE / 2)

        max_x = @tilemap.pixel_width - @window.width
        max_y = @tilemap.pixel_height - @window.height
        
        @camera.x = [[target_cam_x, 0].max, max_x].min
        @camera.y = [[target_cam_y, 0].max, max_y].min
      end

      def draw
        @tilemap.draw(@camera)
        
        @chests.each { |chest| chest.draw(@camera) }
        @npcs.each { |npc| npc.draw(@camera) }
        @player.draw(@camera)

        Gosu.draw_rect(5, 5, 450, 50, Gosu::Color.argb(0xcc_000000), 2)
        @font.draw_text("Space/Enter = Open Menu | Arrows = Move", 10, 10, 3, 1.0, 1.0, Gosu::Color::WHITE)
      end

      def button_down(id)
        if !@player.moving
          if id == Gosu::KB_SPACE || id == Gosu::KB_RETURN || id == Gosu::KB_Z
            @state_manager.push(CommandMenuState.new(@window, @state_manager, self))
          end
        end

        if id == Gosu::KB_ESCAPE
          @state_manager.switch(TitleScreenState.new(@window, @state_manager))
        end
      end
    end
  end
end

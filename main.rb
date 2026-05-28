require 'gosu'

# Carga de la arquitectura base del motor
require_relative 'lib/engine/core/asset_manager'
require_relative 'lib/engine/core/audio_manager'
require_relative 'lib/engine/core/debug_manager'
require_relative 'lib/engine/game_state'
require_relative 'lib/engine/graphics/camera'
require_relative 'lib/engine/graphics/fade_transition_state'
require_relative 'lib/engine/state_manager'

# Carga de la base de datos, sesión y modelos
require_relative 'lib/game/core/text_parser'
require_relative 'lib/game/models/hero'
require_relative 'lib/game/models/monster'
require_relative 'lib/game/models/level'
require_relative 'lib/game/models/spell'
require_relative 'lib/game/models/item'
require_relative 'lib/game/core/database'
require_relative 'lib/game/core/session'

# Carga de la lógica específica del mundo y entidades
require_relative 'lib/game/world/map_decoder'
require_relative 'lib/game/world/tilemap'
require_relative 'lib/game/entities/player'
require_relative 'lib/game/entities/npc'
require_relative 'lib/game/entities/chest'

# Carga de la lógica de estados
require_relative 'lib/game/states/title_screen_state'
require_relative 'lib/game/states/battle_state'
require_relative 'lib/game/states/dialogue_state'
require_relative 'lib/game/states/spell_menu_state'
require_relative 'lib/game/states/item_menu_state'
require_relative 'lib/game/states/shop_menu_state'
require_relative 'lib/game/states/status_menu_state'
require_relative 'lib/game/states/command_menu_state'
require_relative 'lib/game/states/map_exploration_state'

class DragonQuestGame < Gosu::Window
  def initialize
    super(800, 600, false)
    self.caption = "Dragon Quest Engine - Open Source JRPG"

    # Inicializar Base de Datos (JSON)
    Game::Core::Database.load

    # Inyección de dependencias
    @state_manager = Engine::StateManager.new(self)
    
    # Arrancamos con la pantalla de título
    initial_state = Game::States::TitleScreenState.new(self, @state_manager)
    @state_manager.switch(initial_state)
  end

  def update
    @state_manager.update
  end

  def draw
    @state_manager.draw
    
    # Debug Overlay (siempre arriba de todo si está activo)
    if Engine::Core::DebugManager.enabled?
      current_state = @state_manager.instance_variable_get(:@states).last
      if current_state.is_a?(Game::States::MapExplorationState)
        Engine::Core::DebugManager.draw(self, current_state.player, current_state.instance_variable_get(:@camera))
      end
    end
  end

  def button_down(id)
    if id == Gosu::KB_F3
      Engine::Core::DebugManager.toggle
    else
      @state_manager.button_down(id)
    end
  end
end

if __FILE__ == $0
  DragonQuestGame.new.show
end

module Engine
  # Clase base para todos los estados del juego.
  # Sigue el principio Open/Closed: puede extenderse fácilmente
  # sin modificar el StateManager.
  class GameState
    attr_reader :window, :state_manager

    def initialize(window, state_manager)
      @window = window
      @state_manager = state_manager
    end

    # Hooks de ciclo de vida del estado
    def enter; end
    def leave; end

    # Hooks del Game Loop
    def update; end
    def draw; end
    def button_down(id); end
  end
end

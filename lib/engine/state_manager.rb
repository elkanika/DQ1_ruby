module Engine
  # Gestiona el ciclo de vida y las transiciones de los estados del juego.
  # Utiliza una estructura de Pila (Stack) ideal para menús y batallas superpuestas.
  class StateManager
    def initialize(window)
      @window = window
      @states = []
    end

    # Cambia el estado base destruyendo el actual (ideal para Title -> Map)
    def switch(new_state)
      @states.last&.leave
      @states.pop unless @states.empty?
      @states << new_state
      new_state.enter
    end

    # Empuja un estado por encima del actual (ideal para Map -> Menu/Battle)
    def push(new_state)
      @states << new_state
      new_state.enter
    end

    # Elimina el estado superior y vuelve al anterior (ideal para Menu -> Map)
    def pop
      state = @states.pop
      state&.leave
    end

    def update
      @states.last&.update
    end

    def draw
      # Dibujamos todos los estados de abajo hacia arriba.
      # Así los menús y batallas se pueden dibujar con transparencia sobre el mapa.
      @states.each(&:draw)
    end

    def button_down(id)
      @states.last&.button_down(id)
    end
  end
end

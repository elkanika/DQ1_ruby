module Engine
  module Graphics
    # Representa el viewport de la pantalla.
    # Controla qué sección del mundo 2D se está dibujando en la ventana.
    class Camera
      attr_accessor :x, :y
      
      def initialize(x = 0, y = 0)
        @x = x
        @y = y
      end
    end
  end
end

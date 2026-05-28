module Engine
  module Core
    # Gestiona la carga y caché de los recursos (imágenes, sonidos, etc.)
    class AssetManager
      @images = {}
      @tilesets = {}

      # Carga una imagen, cacheándola para futuros usos.
      def self.image(path)
        @images[path] ||= Gosu::Image.new(path, retro: true)
      end

      # Carga un spritesheet y lo divide en un array de imágenes
      def self.tiles(path, tile_width, tile_height)
        cache_key = "#{path}_#{tile_width}x#{tile_height}"
        @tilesets[cache_key] ||= Gosu::Image.load_tiles(path, tile_width, tile_height, retro: true)
      end

      # Limpia la caché si alguna vez fuera necesario
      def self.clear
        @images.clear
        @tilesets.clear
      end
    end
  end
end

module Engine
  module Core
    # Gestiona la carga, caché y reproducción de Efectos de Sonido (SFX) y Música (BGM)
    class AudioManager
      @sounds = {}
      @music = {}

      # Reproduce un efecto de sonido
      def self.play_sfx(path, volume = 1.0)
        @sounds[path] ||= Gosu::Sample.new(path)
        @sounds[path].play(volume)
      rescue => e
        puts "Error reproduciendo SFX #{path}: #{e.message}"
      end

      # Reproduce una música de fondo (loop)
      def self.play_bgm(path, volume = 1.0)
        @music[path] ||= Gosu::Song.new(path)
        @music[path].play(true)
        @music[path].volume = volume
      rescue => e
        puts "Error reproduciendo BGM #{path}: #{e.message}"
      end
      
      def self.stop_bgm
        Gosu::Song.current_song&.stop
      end
    end
  end
end

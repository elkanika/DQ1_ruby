require 'json'

module Game
  module Core
    # Actúa como la RAM principal de nuestro juego.
    # Almacena el estado global que debe persistir entre cambios de mapa/batallas.
    class Session
      attr_accessor :hero

      def initialize
        @hero = Game::Models::Hero.new
      end

      def self.instance
        @instance ||= new
      end
      
      def self.hero
        instance.hero
      end

      # Serializa el estado del héroe a un archivo JSON
      def self.save_game
        h = hero
        data = {
          name: h.name,
          level: h.level,
          hp: h.hp,
          max_hp: h.max_hp,
          mp: h.mp,
          max_mp: h.max_mp,
          strength: h.strength,
          agility: h.agility,
          attack: h.attack,
          defense: h.defense,
          experience: h.experience,
          gold: h.gold,
          keys: h.keys,
          herbs: h.herbs,
          inventory: h.inventory,
          weapon: h.weapon,
          armor: h.armor,
          shield: h.shield,
          spells_byte: h.spells_byte,
          quest_byte: h.quest_byte
        }
        
        Dir.mkdir('save') unless Dir.exist?('save')
        File.write('save/adventure_log.json', JSON.pretty_generate(data))
        puts "Partida guardada exitosamente."
      end

      # Carga el estado del héroe desde un archivo JSON
      def self.load_game
        return false unless File.exist?('save/adventure_log.json')
        
        file = File.read('save/adventure_log.json')
        data = JSON.parse(file)
        
        h = hero
        h.name = data['name']
        h.level = data['level']
        h.hp = data['hp']
        h.max_hp = data['max_hp']
        h.mp = data['mp']
        h.max_mp = data['max_mp']
        h.strength = data['strength']
        h.agility = data['agility']
        h.attack = data['attack']
        h.defense = data['defense']
        h.experience = data['experience']
        h.gold = data['gold']
        h.keys = data['keys']
        h.herbs = data['herbs']
        h.inventory = data['inventory']
        h.weapon = data['weapon']
        h.armor = data['armor']
        h.shield = data['shield']
        h.spells_byte = data['spells_byte']
        h.quest_byte = data['quest_byte']
        
        puts "Partida cargada exitosamente."
        true
      end
    end
  end
end

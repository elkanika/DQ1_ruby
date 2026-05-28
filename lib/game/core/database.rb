require 'json'

module Game
  module Core
    # Clase responsable de cargar y proveer acceso a los datos estáticos (Data-Driven)
    class Database
      @monsters = {}
      @levels = {}
      @spells = {}
      @items = {}

      def self.load
        puts "Cargando base de datos..."
        load_monsters
        load_levels
        load_spells
        load_items
      end

      def self.load_monsters
        file = File.read('data/monsters.json')
        data = JSON.parse(file)
        data.each do |monster_data|
          monster = Game::Models::Monster.new(monster_data)
          @monsters[monster.id] = monster
        end
        puts "-> #{@monsters.size} Monstruos cargados."
      end

      def self.load_levels
        file = File.read('data/levels.json')
        data = JSON.parse(file)
        data.each do |level_data|
          level = Game::Models::Level.new(level_data)
          @levels[level.level] = level
        end
        puts "-> #{@levels.size} Niveles cargados."
      end

      def self.load_spells
        file = File.read('data/spells.json')
        data = JSON.parse(file)
        data.each do |spell_data|
          spell = Game::Models::Spell.new(spell_data)
          @spells[spell.id] = spell
        end
        puts "-> #{@spells.size} Hechizos cargados."
      end

      def self.load_items
        file = File.read('data/items.json')
        data = JSON.parse(file)
        data.each do |item_data|
          item = Game::Models::Item.new(item_data)
          @items[item.id] = item
        end
        puts "-> #{@items.size} Ítems cargados."
      end

      def self.get_monster(id)
        @monsters[id]
      end

      def self.get_level(lvl)
        @levels[lvl]
      end

      def self.get_spell(id)
        @spells[id]
      end

      def self.get_item(id)
        @items[id]
      end
      
      def self.all_spells
        @spells.values
      end
    end
  end
end

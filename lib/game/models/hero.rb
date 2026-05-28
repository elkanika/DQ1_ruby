module Game
  module Models
    # Representa la estructura de datos del Héroe basada 
    # estrictamente en el RAM Map de la ROM original de NES.
    class Hero
      attr_accessor :name
      
      # Stats (0x00C5 - 0x00CD)
      attr_accessor :hp, :mp, :level, :strength, :agility, 
                    :max_hp, :max_mp, :attack, :defense
      
      # Progresión (0x00BA - 0x00BD)
      attr_accessor :experience, :gold

      # Inventario especial (0x00BF, 0x00C0)
      attr_accessor :keys, :herbs

      # Equipo (0x00BE) - Por ahora guardamos IDs o strings
      attr_accessor :weapon, :armor, :shield

      # Inventario general (0x00C1 - 0x00C4) - 8 slots máximo
      attr_accessor :inventory

      # Máscaras de bits (Bitmasks) (0x00CE, 0x00CF)
      attr_accessor :spells_byte, :quest_byte

      def initialize
        @name = "Loto" # Nombre canónico por defecto
        
        # Valores iniciales clásicos al empezar nivel 1
        @level = 1
        @hp = 15
        @max_hp = 15
        @mp = 0
        @max_mp = 0
        @strength = 4
        @agility = 4
        @attack = 4
        @defense = 2
        
        @experience = 0
        @gold = 120

        @keys = 0
        @herbs = 0
        # Iniciamos con una hierba para pruebas
        @inventory = ["HERB"]

        @weapon = "None"
        @armor = "None"
        @shield = "None"

        @spells_byte = 0b00000000
        @quest_byte  = 0b00000000
      end

      # El inventario en DQ1 de NES es de máximo 8 ítems
      def add_item(item_id)
        if @inventory.size < 8
          @inventory << item_id
          true
        else
          false
        end
      end

      def gain_exp(amount)
        messages = ["Thy Experience increases by #{amount}."]
        @experience += amount

        # Comprobar si subimos de nivel (puede ser múltiple si gana mucha exp de golpe)
        while true
          next_level_data = Game::Core::Database.get_level(@level + 1)
          break unless next_level_data && @experience >= next_level_data.exp_required

          # Subir de Nivel
          @level += 1
          @max_hp = next_level_data.max_hp
          @max_mp = next_level_data.max_mp
          @strength = next_level_data.strength
          @agility = next_level_data.agility
          # En DQ real, attack depende de strength + arma. Por ahora subimos ambos.
          @attack = @strength
          @defense = @agility / 2
          
          # Restaurar estado full
          @hp = @max_hp
          @mp = @max_mp

          messages << "Courage and wit have served thee well.\nThou hast been promoted to Level #{@level}!"

          # Aprender hechizo si hay uno
          if next_level_data.spell_id
            spell = Game::Core::Database.get_spell(next_level_data.spell_id)
            if spell && !knows_spell?(spell.bitmask)
              learn_spell(spell.bitmask)
              messages << "Thou hast learned the spell of #{spell.name}!"
            end
          end
        end

        messages
      end

      def known_spells
        Game::Core::Database.all_spells.select do |spell|
          knows_spell?(spell.bitmask)
        end
      end

      def knows_spell?(mask)
        (@spells_byte & mask) != 0
      end

      def learn_spell(mask)
        @spells_byte |= mask
      end

      def has_quest_flag?(mask)
        (@quest_byte & mask) != 0
      end
    end
  end
end

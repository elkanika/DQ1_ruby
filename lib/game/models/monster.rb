module Game
  module Models
    # Modelo de datos que representa los atributos crudos de un monstruo
    # mapeados desde la ROM original de NES.
    class Monster
      attr_reader :id, :name, :strength, :agility, :max_hp, 
                  :sleep_resist, :stopspell_resist, :hurt_resist, 
                  :evasion, :experience, :gold, :pattern
      
      attr_accessor :current_hp

      def initialize(data)
        @id = data['id']
        @name = data['name']
        @strength = data['strength']
        @agility = data['agility']
        @max_hp = data['max_hp']
        @sleep_resist = data['sleep_resist']
        @stopspell_resist = data['stopspell_resist']
        @hurt_resist = data['hurt_resist']
        @evasion = data['evasion']
        @experience = data['experience']
        @gold = data['gold']
        @pattern = data['pattern']
        
        @current_hp = @max_hp
      end

      # Devuelve una instancia fresca del monstruo para usar en combate
      # sin modificar la base de datos estática.
      def clone_for_battle
        self.dup
      end
    end
  end
end

module Game
  module Models
    class Level
      attr_reader :level, :exp_required, :max_hp, :max_mp, :strength, :agility, :spell_id

      def initialize(data)
        @level = data['level']
        @exp_required = data['exp_required']
        @max_hp = data['max_hp']
        @max_mp = data['max_mp']
        @strength = data['strength']
        @agility = data['agility']
        @spell_id = data['spell_id']
      end
    end
  end
end

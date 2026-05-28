module Game
  module Models
    class Spell
      attr_reader :id, :name, :mp_cost, :type, :power, :bitmask

      def initialize(data)
        @id = data['id']
        @name = data['name']
        @mp_cost = data['mp_cost']
        @type = data['type']
        @power = data['power']
        @bitmask = data['bitmask']
      end
    end
  end
end

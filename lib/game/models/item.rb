module Game
  module Models
    class Item
      attr_reader :id, :name, :type, :effect, :power, :price

      def initialize(data)
        @id = data['id']
        @name = data['name']
        @type = data['type'] # "consumable", "equip", "key_item"
        @effect = data['effect']
        @power = data['power']
        @price = data['price']
      end
    end
  end
end

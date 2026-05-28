require_relative '../test_helper'

class HeroTest < Minitest::Test
  def setup
    @hero = Game::Models::Hero.new
  end

  def test_hero_initialization
    assert_equal "Loto", @hero.name
    assert_equal 1, @hero.level
    assert_equal 15, @hero.hp
    assert_equal 120, @hero.gold
  end

  def test_gain_exp_and_level_up
    # El nivel 2 requiere 7 EXP según levels.json
    messages = @hero.gain_exp(7)
    
    assert_equal 2, @hero.level
    assert_equal 22, @hero.max_hp
    assert_includes messages.join, "promoted to Level 2"
  end

  def test_learn_spell_on_level_up
    # El nivel 3 requiere 23 EXP y otorga HEAL
    @hero.gain_exp(23)
    
    assert_equal 3, @hero.level
    assert @hero.knows_spell?(1), "El héroe debería conocer HEAL (bitmask 1)"
  end

  def test_inventory_limit
    8.times { @hero.add_item("HERB") }
    refute @hero.add_item("HERB"), "No debería permitir añadir un 9no ítem"
    assert_equal 8, @hero.inventory.size
  end
end

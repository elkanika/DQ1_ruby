require_relative '../test_helper'

class TextParserTest < Minitest::Test
  def setup
    @hero = Game::Core::Session.hero
    @hero.name = "TestHero"
  end

  def test_parse_hero_name
    input = "Hello, [HERO]!"
    output = Game::Core::TextParser.parse_static(input)
    assert_equal "Hello, TestHero!", output
  end

  def test_paginate_logic
    input = "Line 1\nLine 2\nLine 3\nLine 4\nLine 5"
    pages = Game::Core::TextParser.paginate(input)
    
    assert_equal 2, pages.size
    assert_equal 4, pages[0].size
    assert_equal 1, pages[1].size
  end

  def test_end_tag_pagination
    input = "Welcome!\n[END]\nGoodbye!"
    pages = Game::Core::TextParser.paginate(input)
    
    assert_equal 2, pages.size
    assert_equal ["Welcome!"], pages[0]
    assert_equal ["Goodbye!"], pages[1]
  end
end

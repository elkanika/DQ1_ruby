require 'minitest/autorun'
require 'minitest/reporters'
Minitest::Reporters.use! Minitest::Reporters::SpecReporter.new

# Cargar el motor
require_relative '../lib/engine/game_state'
require_relative '../lib/engine/core/asset_manager'
require_relative '../lib/game/core/text_parser'
require_relative '../lib/game/models/hero'
require_relative '../lib/game/models/monster'
require_relative '../lib/game/models/level'
require_relative '../lib/game/models/spell'
require_relative '../lib/game/core/database'
require_relative '../lib/game/core/session'

# Inicializar base de datos para los tests
Game::Core::Database.load

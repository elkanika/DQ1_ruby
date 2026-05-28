require 'json'

rom_path = 'Dragon Warrior (USA) (Rev 1).nes'
rom_data = File.binread(rom_path)

puts "--- INICIANDO EXTRACCIÓN MASIVA DE LA ROM ---"

# --- DECODIFICADOR DE TEXTO ---
TEXT_TABLE = {}
(0x00..0x09).each { |i| TEXT_TABLE[i] = i.to_s }
(0x0A..0x23).each { |i| TEXT_TABLE[i] = (i - 0x0A + 97).chr } # a-z
(0x24..0x3D).each { |i| TEXT_TABLE[i] = (i - 0x24 + 65).chr } # A-Z
TEXT_TABLE[0x3E] = '"'
TEXT_TABLE[0x3F] = '"'
TEXT_TABLE[0x40] = "'"
TEXT_TABLE[0x41] = "*"
TEXT_TABLE[0x44] = ":"
TEXT_TABLE[0x45] = ".."
TEXT_TABLE[0x46] = "."
TEXT_TABLE[0x47] = "."
TEXT_TABLE[0x48] = ","
TEXT_TABLE[0x49] = "-"
TEXT_TABLE[0x4B] = "?"
TEXT_TABLE[0x4C] = "!"
TEXT_TABLE[0x4D] = ";"
TEXT_TABLE[0x4E] = ")"
TEXT_TABLE[0x4F] = "("
TEXT_TABLE[0x50] = "`"
TEXT_TABLE[0x52] = ".'"
TEXT_TABLE[0x53] = "'"
TEXT_TABLE[0x5F] = " "

# Macros de Control
TEXT_TABLE[0xFC] = "[END]"
TEXT_TABLE[0xFB] = "[PAUSE]"
TEXT_TABLE[0xFE] = "\n"
TEXT_TABLE[0xFF] = "[MENU_END]"
TEXT_TABLE[0xF2] = "[HERO]"
TEXT_TABLE[0xFD] = "[VAR2]" # Item/Monster/Spell name

def decode_string(bytes)
  str = ""
  bytes.each do |b|
    if TEXT_TABLE[b]
      str += TEXT_TABLE[b]
    else
      str += "[%02X]" % b
    end
  end
  str
end

# --- 1. EXTRACCIÓN DE NOMBRES DE MONSTRUOS ---
puts "Extrayendo nombres de monstruos (0x07C80 a 0x07DB1)..."
monster_names = []
offset = 0x07C80
current_bytes = []

while offset <= 0x07DB1
  b = rom_data[offset].ord
  if b == 0xFF # End of string en listas
    monster_names << decode_string(current_bytes)
    current_bytes = []
  else
    current_bytes << b
  end
  offset += 1
end
File.write('data/rom_monster_names.json', JSON.pretty_generate(monster_names))

# --- 2. EXTRACCIÓN DE DIÁLOGOS ---
puts "Extrayendo diálogos NPC (0x08038 a 0x0BCBF)..."
dialogues = []
offset = 0x08038
current_bytes = []

while offset <= 0x0BCBF
  b = rom_data[offset].ord
  if b == 0xFC # End of dialogue string
    # Añadir el FC a la cadena si queremos preservar el [END]
    current_bytes << b
    dialogues << decode_string(current_bytes)
    current_bytes = []
  else
    current_bytes << b
  end
  offset += 1
end

# Evitar guardar un array gigante de 1000 items si no es necesario,
# pero guardémoslo para confirmar.
File.write('data/rom_dialogues.json', JSON.pretty_generate(dialogues))

puts "¡Extracción de texto completada!"

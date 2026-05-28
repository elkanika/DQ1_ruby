module Game
  module World
    # Herramienta para decodificar los datos del mapa RLE de la ROM original de NES.
    # En DQ1, el Overworld map (0x01D6D to 0x02662) está codificado usando Run-Length Encoding 
    # por nibbles (medios bytes):
    # - El 1er nibble es el tipo de tile.
    # - El 2do nibble es la cantidad de repeticiones (count - 1).
    class MapDecoder
      def self.decode_rle(rom_data, start_offset, end_offset)
        decoded_map = []
        current_offset = start_offset

        while current_offset <= end_offset
          byte = rom_data[current_offset].ord
          
          # Extraer nibbles usando operadores bitwise
          # Un byte es 8 bits (ej. 0xA5)
          # high_nibble (A) = byte >> 4
          # low_nibble (5) = byte & 0x0F
          
          tile_id = byte >> 4
          repetitions = (byte & 0x0F) + 1 # "+ 1" porque el valor es count - 1

          repetitions.times do
            decoded_map << tile_id
          end

          current_offset += 1
        end

        decoded_map
      end
      
      # Función de conveniencia para convertir el array 1D decodificado 
      # en una cuadrícula 2D (Array de Arrays)
      def self.to_grid(decoded_map, width)
        grid = []
        decoded_map.each_slice(width) do |row|
          grid << row
        end
        grid
      end
    end
  end
end

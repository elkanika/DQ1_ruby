module Game
  module Core
    # Intérprete de Textos
    # En la ROM original de NES, el texto no es puro ASCII. 
    # Utiliza macros en formato hexadecimal (F2, FD, FC) para inyectar 
    # variables como el nombre del jugador, oro, o pausar la ventana de diálogo.
    # En Ruby usaremos "Text Tags" al estilo [HERO], [MONSTER], [PAUSE] 
    # que imitan este comportamiento de manera más legible.
    class TextParser
      # Parsea un string estático y lo convierte en el texto final a renderizar.
      # Útil para el nombre del héroe o ítems fijos en una sola línea.
      def self.parse_static(text, context = {})
        parsed = text.dup
        # F2: Main Character's Name
        parsed.gsub!('[HERO]', Session.hero.name || "Loto") if parsed.include?('[HERO]')
        
        # F300: Variable 1 (Integers como exp, oro, daño)
        parsed.gsub!('[VAR1]', context[:var1].to_s) if parsed.include?('[VAR1]')
        
        # FD: Variable 2 (Nombres de Monstruos, Hechizos)
        parsed.gsub!('[VAR2]', context[:var2].to_s) if parsed.include?('[VAR2]')
        
        parsed
      end

      # Separa un bloque grande de texto en "Páginas" interactuables
      # basado en los comandos de salto de línea y pausas (FC, FF).
      def self.paginate(text)
        pages = []
        current_page = []
        
        # Separamos por los saltos de línea normales o forzados
        raw_lines = text.split("\n")
        
        raw_lines.each do |line|
          if line.include?('[END]') # FC en hexadecimal (End-string 1, borra la caja)
            clean_line = line.gsub('[END]', '').strip
            current_page << clean_line unless clean_line.empty?
            pages << current_page
            current_page = []
          elsif line.include?('[PAUSE]') # FB en hexadecimal (pausa de medio segundo)
            # Por ahora lo trataremos como un salto de línea interactuable normal
            clean_line = line.gsub('[PAUSE]', '').strip
            current_page << clean_line unless clean_line.empty?
          else
            current_page << line
          end
          
          # Una caja de diálogo en DQ1 de NES típicamente acomoda 3-4 líneas.
          if current_page.size >= 4
            pages << current_page
            current_page = []
          end
        end

        pages << current_page unless current_page.empty?
        pages
      end
    end
  end
end

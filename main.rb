# Picture courtsey Alexander Craxton https://v2test.asciiart.website/art/2525

require 'io/console'
require 'pastel'
require "./freq.rb"
require "./keyboard_mapping.rb"

pastel = Pastel.new
GLOBAL_GAIN = -20 # db

threads = []

# clear the terminal
print "\e[2J\e[H"
puts "Press any key to start playing - press _ (underscore) to quit"
puts """
 _______________________________________
|  | | | |  |  | | | | | |  |  | | | |  |
|  | | | |  |  | | | | | |  |  | | | |  |
|  | | | |  |  | | | | | |  |  | | | |  |
|  |_| |_|  |  |_| |_| |_|  |  |_| |_|  |
|   |   |   |   |   |   |   |   |   |   |
|   |   |   |   |   |   |   |   |   |   |
|___|___|___|___|___|___|___|___|___|___|

"""

loop do
  input = STDIN.getch

  if input == "_"
    return
  end

  # clear the terminal
  print "\e[2J\e[H"

  KEYMAP.each_with_index do |row, i|
    row.each_with_index do |key, j|
      if input == key
        note = NOTEMAP[i][j]
        freq = FREQ[note]

        thread = Thread.new do
          system(`play -nq -t alsa synth 0.2 square #{freq} gain #{GLOBAL_GAIN}`)
        end

        thread[:note] = note

        threads << thread
      end
    end
  end

  # cleanup
  threads.reject! { |t| !t.alive? }

  NOTEMAP.each do |row|
    row.each do |note|
      pressed = false

      threads.each do |t|
        if t[:note] == note
          pressed = true
        end
      end

      # played notes => red
      # sharps/flats => black
      # naturals => white
      note_shape = "#"

      if pressed
        print pastel.red(note_shape)
      else
        if note.include?("#") || note.include?("b")
          print pastel.black(note_shape)
        else
          print pastel.white(note_shape)
        end
      end
    end

    puts
  end
end

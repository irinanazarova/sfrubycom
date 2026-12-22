pin "application"
pin "morphing"
pin "turbo-herb"
pin "invoker_commands"
pin "recording_editor", preload: false
pin "youtube_description", preload: false
pin_all_from "app/javascript/behaviors", under: "behaviors"
pin_all_from "app/javascript/city", under: "city"
pin "@hotwired/turbo", to: "@hotwired--turbo.js" # @8.0.23
pin "avo/application", preload: false

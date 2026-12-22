pin "application"
pin "morphing"
pin "turbo-herb"
pin "invoker_commands"
pin_all_from "app/javascript/behaviors", under: "behaviors"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "@hotwired/turbo", to: "@hotwired--turbo.js" # @8.0.23
pin "avo/application", preload: false

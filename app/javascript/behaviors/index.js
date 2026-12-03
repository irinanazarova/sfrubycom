import { onRuntimeStart } from "turbo-herb"
import header from "behaviors/header"
import sheet from "behaviors/sheet"
import toast from "behaviors/toast"

onRuntimeStart((runtime) => {
  runtime.behaviors.define("data-header", header)
  runtime.behaviors.define("data-sheet", sheet)
  runtime.behaviors.define("data-toast", toast)
})

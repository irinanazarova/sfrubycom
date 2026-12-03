import { onRuntimeStart } from "turbo-herb"
import toast from "behaviors/toast"

// Herb behaviors (https://herb-tools.dev): the data attribute that turns an element into the behavior
onRuntimeStart((runtime) => {
  runtime.behaviors.define("data-toast", toast)
})

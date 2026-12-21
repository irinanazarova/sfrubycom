import { onRuntimeStart } from "turbo-herb"
import autosubmit from "behaviors/autosubmit"
import copy from "behaviors/copy"
import header from "behaviors/header"
import lightbox from "behaviors/lightbox"
import playInView from "behaviors/play_in_view"
import sheet from "behaviors/sheet"
import toast from "behaviors/toast"

onRuntimeStart((runtime) => {
  runtime.behaviors.define("data-autosubmit", autosubmit)
  runtime.behaviors.define("data-copy", copy)
  runtime.behaviors.define("data-header", header)
  runtime.behaviors.define("data-lightbox", lightbox)
  runtime.behaviors.define("data-play-in-view", playInView)
  runtime.behaviors.define("data-sheet", sheet)
  runtime.behaviors.define("data-toast", toast)
})

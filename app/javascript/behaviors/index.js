import { onRuntimeStart } from "turbo-herb"
import autosubmit from "behaviors/autosubmit"
import copy from "behaviors/copy"
import deepLink from "behaviors/deep_link"
import header from "behaviors/header"
import jitModel from "behaviors/jit_model"
import lightbox from "behaviors/lightbox"
import livePreview from "behaviors/live_preview"
import playClip from "behaviors/play_clip"
import race from "behaviors/race"
import recordClick from "behaviors/record_click"
import sheet from "behaviors/sheet"
import tabs from "behaviors/tabs"
import toast from "behaviors/toast"
import viewOnly from "behaviors/view_only"

onRuntimeStart((runtime) => {
  runtime.behaviors.define("data-autosubmit", autosubmit)
  runtime.behaviors.define("data-copy", copy)
  runtime.behaviors.define("data-deep-link", deepLink)
  runtime.behaviors.define("data-header", header)
  runtime.behaviors.define("data-jit-model", jitModel)
  runtime.behaviors.define("data-lightbox", lightbox)
  runtime.behaviors.define("data-live-preview", livePreview)
  runtime.behaviors.define("data-play-clip", playClip)
  runtime.behaviors.define("data-race", race)
  runtime.behaviors.define("data-record-click", recordClick)
  runtime.behaviors.define("data-sheet", sheet)
  runtime.behaviors.define("data-tabs", tabs)
  runtime.behaviors.define("data-toast", toast)
  runtime.behaviors.define("data-view-only", viewOnly)
})

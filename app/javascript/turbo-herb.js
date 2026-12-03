import { StreamActions } from "@hotwired/turbo"
import { Runtime } from "reactionview"

const RUNTIME_OPTIONS = { state: { debounce: 150 } }
const HERB_TEMPLATES = "template[data-herb-manifests], template[data-herb-dependencies], template[data-herb-region]"
const SCOPED_STYLES = "style[data-herb-scoped-styles]"

const startCallbacks = []
const templatesConsumedByRuntime = new Map()
const morphingFrames = new WeakSet()
const frameResponses = new WeakMap()

export function onRuntimeStart(callback) {
  startCallbacks.push(callback)

  const runtime = Runtime.get()
  if (runtime) callback(runtime)
}

function rememberTemplates(templates) {
  for (const template of templates) templatesConsumedByRuntime.set(template.outerHTML, template.cloneNode(true))
}

function restoreTemplates() {
  document.body.append(...[...templatesConsumedByRuntime.values()].map((template) => template.cloneNode(true)))
}

function startRuntime() {
  rememberTemplates(document.querySelectorAll(HERB_TEMPLATES))

  const runtime = Runtime.start(RUNTIME_OPTIONS)

  for (const callback of startCallbacks) callback(runtime)
}

function stopRuntimeBeforePageMorph(event) {
  if (event.detail.renderMethod === "morph") Runtime.get()?.stop()
}

function stopRuntimeBeforeFrameMorph(event) {
  morphingFrames.add(event.target)
  Runtime.get()?.stop()
}

function restartRuntimeAfterFrameMorph(event) {
  if (!morphingFrames.delete(event.target)) return

  restoreTemplates()
  startRuntime()
}

function keepFrameResponse(event) {
  if (event.target.localName === "turbo-frame") frameResponses.set(event.target, event.detail.fetchResponse)
}

function adoptFrameResponseBeforeRender(event) {
  const response = frameResponses.get(event.target)
  if (!response) return

  frameResponses.delete(event.target)

  const render = event.detail.render

  event.detail.render = async (currentElement, newElement) => {
    const html = await response.responseHTML
    if (html) adoptFrameResponse(new DOMParser().parseFromString(html, "text/html"))

    return render(currentElement, newElement)
  }
}

function adoptFrameResponse(doc) {
  adoptMissingStyles(doc.head.querySelectorAll(SCOPED_STYLES))

  const templatesOutsideFrames = [...doc.body.querySelectorAll(HERB_TEMPLATES)].filter((template) => !template.closest("turbo-frame"))
  rememberTemplates(templatesOutsideFrames)
  document.body.append(...templatesOutsideFrames)
}

function adoptMissingStyles(styles) {
  const present = [...document.head.querySelectorAll(SCOPED_STYLES)].map((style) => style.textContent)

  for (const style of styles) {
    if (!present.some((css) => css.includes(style.textContent))) document.head.append(style)
  }
}

StreamActions.herb_state = function () {
  const state = Runtime.get()?.state
  if (!state) return

  const values = JSON.parse(this.getAttribute("values"))

  for (const element of this.targetElements) state.setState(values, { scope: element })
}

startRuntime()

document.addEventListener("turbo:before-render", stopRuntimeBeforePageMorph)
document.addEventListener("turbo:morph", startRuntime)
document.addEventListener("turbo:before-frame-morph", stopRuntimeBeforeFrameMorph)
document.addEventListener("turbo:frame-render", restartRuntimeAfterFrameMorph)
document.addEventListener("turbo:before-fetch-response", keepFrameResponse)
document.addEventListener("turbo:before-frame-render", adoptFrameResponseBeforeRender)

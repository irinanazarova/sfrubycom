import { StreamActions } from "@hotwired/turbo"
import { Runtime } from "reactionview"

// Turbo and Herb (ReActionView) together: the runtime around page morphs, Turbo Frame responses, and a Turbo Stream
// action that sets Herb client state

const RUNTIME_OPTIONS = { state: { debounce: 150 } }
const HERB_TEMPLATES = "template[data-herb-manifests], template[data-herb-dependencies], template[data-herb-region]"
const startCallbacks = []

// A starting runtime reads the Herb templates metadata (manifests, dependencies, parked regions) and removes it from the
// page. Keep copies, so that a restart without a new page (a frame morph) can give them to the new runtime
const knownTemplates = new Map()

function rememberTemplates(templates) {
  for (const template of templates) knownTemplates.set(template.outerHTML, template.cloneNode(true))
}

function restoreTemplates() {
  document.body.append(...[...knownTemplates.values()].map((template) => template.cloneNode(true)))
}

// Runs the callback with the runtime now and after each restart (a restarted runtime forgets what was defined on it)
export function onRuntimeStart(callback) {
  startCallbacks.push(callback)

  const runtime = Runtime.get()
  if (runtime) callback(runtime)
}

function startRuntime() {
  rememberTemplates(document.querySelectorAll(HERB_TEMPLATES))

  const runtime = Runtime.start(RUNTIME_OPTIONS)

  for (const callback of startCallbacks) callback(runtime)
}

startRuntime()

// The runtime does not follow a page morph (a click on a `data-herb-*` button after a morph hangs the page):
// stop it before the morph and start it again on the new DOM
document.addEventListener("turbo:before-render", (event) => {
  if (event.detail.renderMethod === "morph") Runtime.get()?.stop()
})

document.addEventListener("turbo:morph", startRuntime)

// The same for a frame morph (a frame with `refresh="morph"` that reloads): the morph reuses the comment nodes that mark
// Herb regions by their position, so a region that moved (for example, content that a Turbo Stream added) loses its markers
const morphingFrames = new WeakSet()

document.addEventListener("turbo:before-frame-morph", (event) => {
  morphingFrames.add(event.target)
  Runtime.get()?.stop()
})

document.addEventListener("turbo:frame-render", (event) => {
  if (!morphingFrames.delete(event.target)) return

  restoreTemplates()
  startRuntime()
})

// A Turbo Frame takes only the <turbo-frame> of the response. Before the frame renders, add what the frame content
// needs from the rest of the response: the scoped styles (in the head, once per definition) and the Herb templates
// metadata (manifests, dependencies, parked regions; in the body), so the runtime knows the templates of the frame
const frameResponses = new WeakMap()

document.addEventListener("turbo:before-fetch-response", (event) => {
  if (event.target.localName === "turbo-frame") frameResponses.set(event.target, event.detail.fetchResponse)
})

document.addEventListener("turbo:before-frame-render", (event) => {
  const response = frameResponses.get(event.target)
  if (!response) return

  frameResponses.delete(event.target)

  const render = event.detail.render

  event.detail.render = async (currentElement, newElement) => {
    const html = await response.responseHTML
    if (html) adoptFrameResponse(new DOMParser().parseFromString(html, "text/html"))

    return render(currentElement, newElement)
  }
})

function adoptStyles(styles) {
  const present = [...document.head.querySelectorAll("style[data-herb-scoped-styles]")].map((style) => style.textContent)

  for (const style of styles) {
    if (!present.some((css) => css.includes(style.textContent))) document.head.append(style)
  }
}

function adoptFrameResponse(doc) {
  adoptStyles(doc.head.querySelectorAll("style[data-herb-scoped-styles]"))

  const templates = [...doc.body.querySelectorAll(HERB_TEMPLATES)].filter((template) => !template.closest("turbo-frame"))
  rememberTemplates(templates)
  document.body.append(...templates)
}

// <turbo-stream action="herb_state" target="..." values='{"reaction_count":3}'> (or `targets`, a CSS selector)
// sets the client state of the Herb template around each target element
StreamActions.herb_state = function () {
  const state = Runtime.get()?.state
  if (!state) return

  const values = JSON.parse(this.getAttribute("values"))

  for (const element of this.targetElements) state.setState(values, { scope: element })
}

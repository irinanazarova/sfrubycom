import { StreamActions } from "@hotwired/turbo"

// Page refreshes morph the page (`turbo_refreshes_with method: :morph`). Keep the client state that the server does not know,
// as in https://evilmartians.com/chronicles/hotwire-rails-summit-interactive-multi-step-forms-peak-ux

// An element keeps the attributes that it lists in `data-turbo-morph-permanent-attrs` (for example, an open thread)
document.addEventListener("turbo:before-morph-attribute", (event) => {
  const permanent = event.target.getAttribute("data-turbo-morph-permanent-attrs")?.split(/\s+/) ?? []

  if (permanent.includes(event.detail.attributeName)) event.preventDefault()
})

// A page refresh (a visit to the current URL) runs without a view transition: Turbo would draw the page as snapshots
// for a moment, and a snapshot loses live effects (the header blur blinks). The new page brings the meta tag back
document.addEventListener("turbo:visit", (event) => {
  if (event.detail.url === window.location.href) document.querySelector('meta[name="view-transition"]')?.remove()
})

// <turbo-stream action="refresh_frame" target="..."> reloads a frame (a morph with `refresh="morph"`), like a page
// refresh but for one frame. Signals that come close together reload the frame once
const frameRefreshes = new WeakMap()

StreamActions.refresh_frame = function () {
  for (const frame of this.targetElements) {
    clearTimeout(frameRefreshes.get(frame))
    frameRefreshes.set(frame, setTimeout(() => frame.reload(), 150))
  }
}

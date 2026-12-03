import { StreamActions } from "@hotwired/turbo"

const FRAME_REFRESH_DEBOUNCE_MS = 150
const pendingFrameRefreshes = new WeakMap()

function keepPermanentAttributes(event) {
  const permanent = event.target.getAttribute("data-turbo-morph-permanent-attrs")?.split(/\s+/) ?? []

  if (permanent.includes(event.detail.attributeName)) event.preventDefault()
}

function skipViewTransitionOnPageRefresh(event) {
  if (event.detail.url === window.location.href) document.querySelector('meta[name="view-transition"]')?.remove()
}

document.addEventListener("turbo:before-morph-attribute", keepPermanentAttributes)
document.addEventListener("turbo:visit", skipViewTransitionOnPageRefresh)

StreamActions.refresh_frame = function () {
  for (const frame of this.targetElements) {
    clearTimeout(pendingFrameRefreshes.get(frame))
    pendingFrameRefreshes.set(frame, setTimeout(() => frame.reload(), FRAME_REFRESH_DEBOUNCE_MS))
  }
}

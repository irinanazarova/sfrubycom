const START_AT_VISIBLE_RATIO = 0.5

const races = new WeakMap()

const flushStyles = (element) => element.getBoundingClientRect()

function restartAnimations(element) {
  delete element.dataset.running
  flushStyles(element)
  element.dataset.running = ""
}

export default {
  connect(element) {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return

    const replayButton = element.querySelector("[data-race-replay]")

    const run = () => restartAnimations(element)

    const observer = new IntersectionObserver(([entry]) => {
      if (!entry.isIntersecting) return
      run()
      observer.disconnect()
    }, { threshold: START_AT_VISIBLE_RATIO })

    observer.observe(element)
    replayButton.hidden = false
    replayButton.addEventListener("click", run)
    races.set(element, { observer, replayButton, run })
  },

  disconnect(element) {
    const race = races.get(element)
    if (!race) return

    race.observer.disconnect()
    race.replayButton.removeEventListener("click", race.run)
    races.delete(element)
  }
}

const models = new WeakMap()

export default {
  connect(element) {
    const thresholdCalls = Number(element.dataset.thresholdCalls)
    const callsPerClick = Number(element.dataset.callsPerClick)
    const callButton = element.querySelector("[data-jit-call]")
    const resetButton = element.querySelector("[data-jit-reset]")
    const callsLabel = element.querySelector("[data-jit-calls]")
    const blocks = [...element.querySelectorAll("[data-state]")]
    let calls = 0

    const show = () => {
      const compiled = calls >= thresholdCalls
      const countedBlocks = Math.floor(Math.min(calls / thresholdCalls, 1) * blocks.length)

      element.toggleAttribute("data-compiled", compiled)
      callsLabel.textContent = Math.min(calls, thresholdCalls)
      callButton.disabled = compiled
      blocks.forEach((block, index) => {
        block.dataset.state = compiled ? "compiled" : (index < countedBlocks ? "counted" : "interpreted")
      })
    }

    const call = () => { calls += callsPerClick; show() }
    const reset = () => { calls = 0; show() }

    callButton.hidden = false
    resetButton.hidden = false
    callButton.addEventListener("click", call)
    resetButton.addEventListener("click", reset)
    models.set(element, { callButton, resetButton, call, reset })
  },

  disconnect(element) {
    const model = models.get(element)
    if (!model) return

    model.callButton.removeEventListener("click", model.call)
    model.resetButton.removeEventListener("click", model.reset)
    models.delete(element)
  }
}

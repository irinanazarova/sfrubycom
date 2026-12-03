// The flash messages (`layouts/_flash`): a popover in the top layer. A message with `data-dismiss-after` (milliseconds)
// hides by itself (the timer waits while the pointer is over it); the close button hides a message at once
const timers = new WeakMap()

export default {
  connect(element) {
    if (!element.matches(":popover-open")) element.showPopover()

    element.addEventListener("click", closeMessage)

    for (const message of element.querySelectorAll("[data-dismiss-after]")) {
      startTimer(message)
      message.addEventListener("mouseenter", stopTimer)
      message.addEventListener("mouseleave", restartTimer)
    }
  },

  disconnect(element) {
    element.removeEventListener("click", closeMessage)

    for (const message of element.querySelectorAll("[data-dismiss-after]")) clearTimeout(timers.get(message))
  }
}

function startTimer(message) {
  timers.set(message, setTimeout(() => removeMessage(message), Number(message.dataset.dismissAfter)))
}

function stopTimer(event) {
  clearTimeout(timers.get(event.currentTarget))
}

function restartTimer(event) {
  startTimer(event.currentTarget)
}

function closeMessage(event) {
  const button = event.target.closest("[data-toast-close]")
  if (button) removeMessage(button.closest("[data-toast-message]"))
}

function removeMessage(message) {
  const toast = message.closest("[data-toast]")

  message.remove()
  if (toast && !toast.querySelector("[data-toast-message]")) toast.remove()
}

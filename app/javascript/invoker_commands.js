const INVOKER_COMMANDS_SUPPORTED = "commandForElement" in HTMLButtonElement.prototype
const LIGHT_DISMISS_SUPPORTED = "closedBy" in HTMLDialogElement.prototype

function runCommand(event) {
  const invoker = event.target.closest("button[commandfor]")
  const dialog = invoker && document.getElementById(invoker.getAttribute("commandfor"))
  if (!(dialog instanceof HTMLDialogElement)) return

  const command = invoker.getAttribute("command")
  if (command === "show-modal" && !dialog.open) {
    dialog.showModal()
    dialog.dispatchEvent(new CustomEvent("invoker:open", { detail: { source: invoker } }))
  }
  if (command === "close") dialog.close()
}

function closeOnBackdropClick(event) {
  const dialog = event.target
  if (!(dialog instanceof HTMLDialogElement) || !dialog.open || dialog.getAttribute("closedby") !== "any") return

  const box = dialog.getBoundingClientRect()
  const outside = event.clientX < box.left || event.clientX > box.right || event.clientY < box.top || event.clientY > box.bottom
  if (outside) dialog.close()
}

if (!INVOKER_COMMANDS_SUPPORTED) document.addEventListener("click", runCommand)
if (!LIGHT_DISMISS_SUPPORTED) document.addEventListener("click", closeOnBackdropClick)

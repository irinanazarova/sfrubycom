export default {
  connect(element) {
    const dialog = element.querySelector("[data-lightbox-dialog]")
    const image = dialog.querySelector("[data-lightbox-image]")
    const counter = dialog.querySelector("[data-lightbox-counter]")
    const photoLinks = () => [...element.querySelectorAll("[data-lightbox-photo]")]
    let currentIndex = 0

    const show = (index) => {
      const links = photoLinks()
      currentIndex = (index + links.length) % links.length
      const link = links[currentIndex]
      image.src = link.href
      image.alt = link.querySelector("img")?.alt ?? ""
      counter.textContent = `${currentIndex + 1} / ${links.length}`
    }
    const openClickedPhoto = (event) => {
      const link = event.target.closest("[data-lightbox-photo]")
      const opensInNewTab = event.metaKey || event.ctrlKey || event.shiftKey
      if (!link || opensInNewTab) return
      event.preventDefault()
      show(photoLinks().indexOf(link))
      dialog.showModal()
    }
    const closeOrStep = (event) => {
      const clickedBackdrop = event.target === dialog
      if (event.target.closest("[data-lightbox-close]")) dialog.close()
      else if (event.target.closest("[data-lightbox-previous]")) show(currentIndex - 1)
      else if (event.target.closest("[data-lightbox-next]")) show(currentIndex + 1)
      else if (clickedBackdrop) dialog.close()
    }
    const stepWithArrowKeys = (event) => {
      if (event.key === "ArrowRight") show(currentIndex + 1)
      if (event.key === "ArrowLeft") show(currentIndex - 1)
    }
    const closeBeforeCache = () => dialog.close()

    element.addEventListener("click", openClickedPhoto)
    dialog.addEventListener("click", closeOrStep)
    dialog.addEventListener("keydown", stepWithArrowKeys)
    document.addEventListener("turbo:before-cache", closeBeforeCache)
    handlers.set(element, { dialog, openClickedPhoto, closeOrStep, stepWithArrowKeys, closeBeforeCache })
  },

  disconnect(element) {
    const { dialog, openClickedPhoto, closeOrStep, stepWithArrowKeys, closeBeforeCache } = handlers.get(element) ?? {}
    element.removeEventListener("click", openClickedPhoto)
    dialog?.removeEventListener("click", closeOrStep)
    dialog?.removeEventListener("keydown", stepWithArrowKeys)
    document.removeEventListener("turbo:before-cache", closeBeforeCache)
  }
}

const handlers = new WeakMap()

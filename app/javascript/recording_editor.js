import { onRuntimeStart } from "turbo-herb"
import { creditsIn, secondsOf, talksIn, timeOf } from "youtube_description"

const YOUTUBE_ORIGIN = "https://www.youtube-nocookie.com"
const YOUTUBE_ID = /(?:youtu\.be\/|youtube(?:-nocookie)?\.com\/(?:watch\?(?:\S*&)?v=|live\/|embed\/|shorts\/)|^(?=[\w-]{11}$))([\w-]{11})(?![\w-])/

const optionsOf = (id) => [...document.getElementById(id).options].map((it) => it.value)
const field = (row, name) => row.querySelector(`[data-field="${name}"]`)

const recordingEditor = {
  connect(form) {
    const list = form.querySelector("[data-talks]")
    const template = form.querySelector("[data-new-row]")
    const player = form.querySelector("[data-player]")
    const youtubeUrl = form.querySelector("[data-youtube-url]")
    const description = form.querySelector("[data-description]")
    const pasteResult = form.querySelector("[data-paste-result]")
    const creditByName = new Map(optionsOf("known-speakers").map((it) => [creditsIn(it)[0].name.toLowerCase(), it]))
    const companies = new Set(optionsOf("known-companies").map((it) => it.toLowerCase()))
    const abort = new AbortController()
    const on = (target, type, listener) => target.addEventListener(type, listener, { signal: abort.signal })
    let saving = false
    let playerSecond = 0

    const rows = () => [...list.querySelectorAll("[data-talk-row]")]
    const blank = (row) => ["start", "title", "speakers"].every((name) => !field(row, name).value.trim())
    const nextIndex = () => Math.max(-1, ...rows().map((row) => Number(field(row, "title").name.match(/\[(\d+)\]/)[1]))) + 1
    const addRow = (values = {}) => {
      const holder = document.createElement("ol")
      holder.innerHTML = template.innerHTML.replaceAll("[NEW]", `[${nextIndex()}]`)
      const row = holder.querySelector("[data-talk-row]")
      Object.entries(values).forEach(([name, value]) => { field(row, name).value = value })
      list.append(row)
      markNewNames(row)
      return row
    }
    const keepBlankLastRow = () => {
      if (!rows().length || !blank(rows().at(-1))) addRow()
    }
    const setRemoved = (row, removed) => {
      row.toggleAttribute("data-removed", removed)
      field(row, "removed").value = removed ? "1" : ""
    }
    const markNewNames = (row) => {
      const unknown = creditsIn(field(row, "speakers").value).flatMap(({ name, company }) => [
        creditByName.has(name.toLowerCase()) ? null : name,
        !company || companies.has(company.toLowerCase()) ? null : company
      ]).filter(Boolean)
      row.querySelector("[data-new-names]").textContent = unknown.length ? `New: ${unknown.join(", ")}` : ""
    }

    const fillFromDescription = () => {
      const talks = talksIn(description.value, { creditFor: (name) => creditByName.get(name.toLowerCase()) })
      if (!talks.length) return

      const untimedRows = rows().filter((row) => !field(row, "start").value.trim())
      talks.forEach(({ start, title }) => {
        const row = untimedRows.find((it) => field(it, "title").value.trim().toLowerCase() === title.toLowerCase())
        if (row) field(row, "start").value = start
      })
      const filledSeconds = new Set(rows().map((row) => secondsOf(field(row, "start").value)))
      const added = talks.filter(({ start }) => !filledSeconds.has(secondsOf(start)))
      const speakersNamed = added.some(({ speakers }) => speakers)
      rows().filter(blank).forEach((row) => row.remove())
      added.forEach((talk) => setRemoved(addRow(talk), speakersNamed && !talk.speakers))
      sortRows()
      keepBlankLastRow()

      const crossedOut = speakersNamed ? added.filter(({ speakers }) => !speakers).length : 0
      pasteResult.textContent = `Talks added: ${added.length - crossedOut}. Lines crossed out: ${crossedOut}. Already in the list: ${talks.length - added.length}.`
      description.value = ""
    }
    const sortRows = () => {
      let latest = 0
      rows().map((row) => {
        latest = secondsOf(field(row, "start").value) ?? latest
        return { row, second: latest }
      }).sort((a, b) => a.second - b.second).forEach(({ row }) => list.append(row))
    }

    const tellPlayer = (message) => player.contentWindow?.postMessage(JSON.stringify(message), YOUTUBE_ORIGIN)
    const command = (func, ...args) => tellPlayer({ event: "command", func, args })
    const loadPlayer = () => {
      const id = youtubeUrl.value.trim().match(YOUTUBE_ID)?.[1]
      const source = id ? `${YOUTUBE_ORIGIN}/embed/${id}?enablejsapi=1&rel=0&origin=${encodeURIComponent(location.origin)}` : "about:blank"
      if (player.getAttribute("src") === source) return

      playerSecond = 0
      player.src = source
    }
    const readPlayerTime = (event) => {
      if (event.origin !== YOUTUBE_ORIGIN || event.source !== player.contentWindow) return

      const { info } = JSON.parse(event.data)
      if (typeof info?.currentTime === "number") playerSecond = info.currentTime
    }

    on(player, "load", () => tellPlayer({ event: "listening", id: "recording" }))
    on(window, "message", readPlayerTime)
    on(youtubeUrl, "input", loadPlayer)
    on(description, "input", fillFromDescription)
    on(list, "input", (event) => {
      const row = event.target.closest("[data-talk-row]")
      if (event.target.dataset.field === "speakers") markNewNames(row)
      keepBlankLastRow()
    })
    on(list, "click", (event) => {
      const button = event.target.closest("button")
      const row = button?.closest("[data-talk-row]")
      if (!row) return

      if ("toggleRemoved" in button.dataset) setRemoved(row, !row.hasAttribute("data-removed"))
      if ("usePlayerTime" in button.dataset) {
        field(row, "start").value = timeOf(playerSecond)
        keepBlankLastRow()
        field(row, "title").focus()
      }
      if ("play" in button.dataset) {
        command("seekTo", secondsOf(field(row, "start").value) ?? 0, true)
        command("playVideo")
      }
    })
    on(form, "submit", (event) => {
      if (saving) {
        event.preventDefault()
        event.stopImmediatePropagation()
      }
      saving = true
    })
    on(form, "turbo:submit-end", () => { saving = false })
    on(form, "keydown", (event) => {
      if (event.key !== "Enter") return
      if (event.metaKey || event.ctrlKey) {
        event.preventDefault()
        if (!event.repeat) form.requestSubmit()
        return
      }
      if (!event.target.matches("input[type='text']")) return

      event.preventDefault()
      const nextRow = event.target.closest("[data-talk-row]")?.nextElementSibling
      if (nextRow) field(nextRow, event.target.dataset.field).focus()
    })

    rows().forEach(markNewNames)
    keepBlankLastRow()
    loadPlayer()
    abortControllers.set(form, abort)
  },

  disconnect(form) {
    abortControllers.get(form)?.abort()
  }
}

const abortControllers = new WeakMap()

onRuntimeStart((runtime) => runtime.behaviors.define("data-recording-editor", recordingEditor))

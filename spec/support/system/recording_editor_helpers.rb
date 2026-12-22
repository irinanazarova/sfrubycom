module RecordingEditorHelpers
  def paste_youtube_description(text)
    page.execute_script(<<~JS, text)
      const field = document.querySelector("[data-description]")
      field.value = arguments[0]
      field.dispatchEvent(new Event("input", {bubbles: true}))
    JS
  end
end

RSpec.configure { it.include RecordingEditorHelpers, type: :system }

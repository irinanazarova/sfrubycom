module PostsHelper
  def prose_with_stars(html, repositories:)
    fragment = Nokogiri::HTML5.fragment(html)
    fragment.css("a[href]").each do |link|
      name = GithubUrl.repository_name(link["href"])
      link.add_next_sibling(" " + render("stars/button", name:, repository: repositories[name.downcase], compact: true)) if name
    end
    fragment.to_html.html_safe
  end

  def star_form_id = "star-form"

  def star_slot(repository_name) = repository_name.downcase

  def stars_count(repository) = number_to_human(repository.stars_count, units: {thousand: "k", million: "M"}, format: "%n%u", precision: 2)

  def clip_byline(clip, video)
    chapter = clip_chapter(clip, video)
    chapter && talk_byline(chapter.talk)
  end

  def clip_title(clip, video) = clip.caption || clip_chapter(clip, video)&.talk&.display_title || video&.title || t("posts.watch")

  def clip_time(clip) = (clock_time(clip.start_second) if clip.start_second.positive?)

  private

  def clip_chapter(clip, video)
    whole_recording = video&.chapters&.many? && clip.start_second.zero?
    video&.chapter_at(clip.start_second) unless whole_recording
  end
end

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
    chapter && talk_byline_of(chapter.talk)
  end

  def clip_title(clip, video) = clip.caption || clip_chapter(clip, video)&.talk&.display_title || video&.title || t("posts.watch")

  def clip_time(clip)
    return if clip.start_second.zero?

    minutes, seconds = clip.start_second.divmod(60)
    hours, minutes = minutes.divmod(60)
    hours.positive? ? format("%d:%02d:%02d", hours, minutes, seconds) : format("%d:%02d", minutes, seconds)
  end

  def author_sprite(person)
    person.talk_speakers.with_attached_sprite.order(id: :desc).map(&:sprite).find(&:attached?)
  end

  private

  def clip_chapter(clip, video)
    video&.chapters&.select { it.start_second.to_i <= clip.start_second }&.last
  end

  def talk_byline_of(talk) = [talk.speaker_names.join(", "), talk.speaker_company_names.first].compact_blank.join(", ")
end

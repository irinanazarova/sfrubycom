class Avo::Resources::Post < Avo::BaseResource
  include Avo::FoundBySlug

  BODY_HELP = "Markdown. A link alone on its line becomes a card: a GitHub repository gets a star button, " \
    "a YouTube link gets a player that starts at its ?t= second (write [your caption](link) to caption it). " \
    "Images alone on their lines make a gallery. Big numbers: a code block marked stats, with a line like 11 | meetups for each. " \
    "In the Wrapped look, each ## heading starts a new scene."

  class PublishAction < Avo::BaseAction
    self.name = "Publish"
    self.message = "Puts the post on /blog and in the RSS feed, dated now."

    def handle(query:, **)
      not_published = query.reject(&:publish)
      return succeed("Published") if not_published.empty?

      error("Not published: #{not_published.map { "#{it.title} (#{it.errors.full_messages.to_sentence})" }.join("; ")}")
    end
  end

  class UnpublishAction < Avo::BaseAction
    self.name = "Back to draft"
    self.message = "Takes the post off /blog. Only organizers can open it then."

    def handle(query:, **)
      still_public = query.reject(&:unpublish)
      return succeed("Back to draft") if still_public.empty?

      error("Still public: #{still_public.map { "#{it.title} (#{it.errors.full_messages.to_sentence})" }.join("; ")}")
    end
  end

  class EmailSubscribersAction < Avo::BaseAction
    self.name = "Email subscribers"
    self.message = -> { "Emails \"#{Array(query).map(&:title).to_sentence}\" to everyone who asked for new posts (#{BlogSubscription.count} now): the title, the summary and a link. This works once for each post. \"Back to draft\" stops the emails that did not leave yet, and they cannot be sent later." }

    def handle(query:, **)
      return error("Choose one post") unless query.one?

      post = query.first
      return error("Not sent: its email was already started") if post.emailed_at
      return error("Not sent: the post is not public yet") unless post.published?

      PostEmailJob.perform_later(post)
      succeed "The email is on its way"
    end
  end

  self.icon = "tabler/outline/writing"
  self.title = :title
  self.includes = [:author, :event]
  self.default_sort_column = :created_at
  self.external_link = -> { main_app.post_path(record) }

  def fields
    field :id, as: :id, hide_on: :index
    field :title, as: :text, link_to_record: true
    field :summary, as: :textarea, hide_on: :index, rows: 2, help: "One or two sentences: the card on /blog, search results and link previews show it. Needed to publish"
    field :body, as: :markdown, always_show: true, help: BODY_HELP
    field :look, as: :select, enum: ::Post.looks, default: "article", help: "Article: a page to read. Wrapped: a full-screen scene for each section"
    field :author, as: :belongs_to, searchable: false
    field :event, as: :belongs_to, help: "The meetup the post is about, if any"
    field :slug, as: :text, hide_on: :index, help: "The address: /blog/<slug>. Blank: made from the title. Keep it once published"
    field :share_image, as: :file, is_image: true, accept: "image/png,image/jpeg", hide_on: :index, help: "What Slack, LinkedIn and X show beside the link: 1200x630. Blank: the common image of the blog"
    field :published_at, as: :date_time, timezone: AppConfig.time_zone, help: "Empty: a draft that only organizers can open. The Publish action sets it"
    field :emailed_at, as: :date_time, disabled: true, hide_on: :forms, timezone: AppConfig.time_zone, help: "When the subscribers got it. The Email subscribers action sends it"
  end

  def actions
    action PublishAction
    action UnpublishAction
    action EmailSubscribersAction
  end
end

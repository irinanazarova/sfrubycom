class JobBoard < ApplicationRecord
  Location = Data.define(:kind, :org)

  BOARD_URLS = {
    "greenhouse" => %r{\Ahttps://(?:job-boards|boards)\.greenhouse\.io/(?<org>[a-z0-9]+)(?=[/?#]|\z)}i,
    "ashby" => %r{\Ahttps://jobs\.ashbyhq\.com/(?<org>[a-z0-9.-]+)(?=[/?#]|\z)}i,
    "lever" => %r{\Ahttps://jobs\.lever\.co/(?<org>[a-z0-9-]+)(?=[/?#]|\z)}i
  }.freeze
  KINDS = BOARD_URLS.keys.freeze
  CAREERS_PAGES = {
    %r{\Ahttps://thatch\.com/jobs/} => Location.new(kind: "greenhouse", org: "thatch"),
    %r{\Ahttps://(?:www\.)?angellist\.com/careers/} => Location.new(kind: "lever", org: "angellist"),
    %r{\Ahttps://stripe\.com/jobs/} => Location.new(kind: "greenhouse", org: "stripe"),
    %r{\Ahttps://prizepicks\.com/position} => Location.new(kind: "greenhouse", org: "prizepicks"),
    %r{\Ahttps://careers\.upstart\.com/} => Location.new(kind: "greenhouse", org: "upstart"),
    %r{\Ahttps://(?:www\.)?stitchfix\.com/careers/} => Location.new(kind: "greenhouse", org: "stitchfix"),
    %r{\Ahttps://(?:www\.)?nexhealth\.com/careers/} => Location.new(kind: "greenhouse", org: "nexhealth"),
    %r{\Ahttps://(?:www\.)?chronograph\.pe/jobs/} => Location.new(kind: "greenhouse", org: "chronograph"),
    %r{\Ahttps://(?:www\.)?opendate\.io/careers/} => Location.new(kind: "greenhouse", org: "opendate"),
    %r{\Ahttps://careers\.whop\.com/} => Location.new(kind: "ashby", org: "whop")
  }.freeze

  belongs_to :company, optional: true

  normalizes :org, with: -> { it.strip.downcase }

  validates :kind, inclusion: {in: KINDS}
  validates :org, presence: true, uniqueness: {scope: :kind}

  def self.locate(url)
    BOARD_URLS.each do |kind, board_url|
      match = board_url.match(url.to_s)
      return Location.new(kind:, org: match[:org].downcase) if match
    end
    CAREERS_PAGES.find { |careers_page, _| careers_page.match?(url.to_s) }&.last
  end

  def self.track_job_urls
    Job.includes(:company).find_each do |job|
      location = locate(job.url) or next
      board = find_or_create_by!(kind: location.kind, org: location.org)
      board.update!(company: job.company) if board.company.nil? && job.company
    end
  end

  def location = Location.new(kind:, org:)

  def url = "#{JobBoards.reader(kind)::BOARD_PAGE}#{org}"
end

class Conference::Day < ApplicationRecord
  self.table_name = "conference_days"

  include Revisable

  belongs_to :conference

  validates :date, presence: true, uniqueness: {scope: :conference_id}
  validates :date, inclusion: {in: ->(day) { day.conference.starts_on..day.conference.ends_on }, message: :outside_conference}, allow_nil: true, if: :conference
  validate :links_have_label_and_url

  def self.parse_links(json)
    JSON.parse(json.presence || "[]")
  rescue JSON::ParserError
    json
  end

  def number = conference.day_number(date)

  private

  def links_have_label_and_url
    errors.add(:links, :not_a_list) unless links.is_a?(Array) && links.all? { link?(it) }
  end

  def link?(entry) = entry.is_a?(Hash) && entry.values_at("label", "url").all? { it.is_a?(String) && it.present? }
end

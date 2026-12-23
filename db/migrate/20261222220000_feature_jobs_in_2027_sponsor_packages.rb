class FeatureJobsIn2027SponsorPackages < ActiveRecord::Migration[8.2]
  WORDINGS = {
    benefits: {
      "Unlimited SF Ruby job board postings for a year" => "Unlimited featured jobs on the SF Ruby job board for a year",
      "3 SF Ruby job board postings" => "3 featured jobs on the SF Ruby job board",
      "1 SF Ruby job board posting" => "1 featured job on the SF Ruby job board"
    },
    summary: {"a year of job postings" => "a year of featured jobs"}
  }.freeze

  def up = each_wording { |column, posting, featuring| reword(column, from: posting, to: featuring) }

  def down = each_wording { |column, posting, featuring| reword(column, from: featuring, to: posting) }

  private

  def each_wording
    WORDINGS.each { |column, wordings| wordings.each { |posting, featuring| yield column, posting, featuring } }
  end

  def reword(column, from:, to:)
    execute <<~SQL.squish
      UPDATE sponsor_packages SET #{column} = replace(#{column}, #{quote(from)}, #{quote(to)})
      WHERE conference_id IN (SELECT id FROM conferences WHERE year = 2027)
    SQL
  end
end

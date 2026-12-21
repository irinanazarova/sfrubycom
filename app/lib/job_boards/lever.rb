class JobBoards::Lever < JobBoards::Reader
  BOARD_PAGE = "https://jobs.lever.co/"
  REMOTE_WORKPLACE = "remote"

  private

  def readable?(data) = data.is_a?(Array)

  def api_url = "https://api.lever.co/v0/postings/#{org}?mode=json"

  def read(data)
    data.map do |job|
      categories = job["categories"].to_h
      JobBoards::Posting.new(id: job.fetch("id"), title: job["text"], url: job["hostedUrl"],
        location: places(categories["location"], categories["allLocations"].to_a, (REMOTE if job["workplaceType"] == REMOTE_WORKPLACE)),
        department: categories["team"] || categories["department"], published_on: (Time.zone.at(job["createdAt"] / 1.second.in_milliseconds).to_date if job["createdAt"]),
        pay: pay(job["salaryRange"]), text: [job["descriptionPlain"], *job["lists"].to_a.map { plain_text(it["content"]) }, job["additionalPlain"]].compact.join("\n"))
    end
  end

  def pay(range)
    return if range.blank? || range["min"].blank?

    "#{range["currency"]} #{range["min"]} - #{range["max"]}".strip
  end
end

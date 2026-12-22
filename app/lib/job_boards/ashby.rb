class JobBoards::Ashby < JobBoards::Reader
  BOARD_PAGE = "https://jobs.ashbyhq.com/"

  private

  def api_url = "https://api.ashbyhq.com/posting-api/job-board/#{org}?includeCompensation=true"

  def read(data)
    data["jobs"].reject { it["isListed"] == false }.map do |job|
      JobBoards::Posting.new(id: job.fetch("id"), title: job["title"], url: job["jobUrl"],
        location: places(job["location"], (REMOTE if job["isRemote"]), job.dig("address", "postalAddress", "addressCountry"), job["secondaryLocations"].to_a.pluck("location")),
        department: job["department"], published_on: date(job["publishedAt"]), pay: job.dig("compensation", "compensationTierSummary"), text: job["descriptionPlain"])
    end
  end
end

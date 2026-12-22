class JobBoards::Greenhouse < JobBoards::Reader
  BOARD_PAGE = "https://job-boards.greenhouse.io/"

  private

  def api_url = "https://boards-api.greenhouse.io/v1/boards/#{org}/jobs?content=true"

  def read(data)
    data["jobs"].map do |job|
      JobBoards::Posting.new(id: job.fetch("id"), title: job["title"], url: posting_url(job), company_name: job["company_name"],
        location: job.dig("location", "name"), department: job["departments"].to_a.pluck("name").join(", "),
        published_on: date(job["first_published"]), text: plain_text(job["content"]))
    end
  end

  def posting_url(job)
    url = job["absolute_url"].to_s
    url.include?("greenhouse.io") ? url : "#{BOARD_PAGE}#{org}/jobs/#{job.fetch("id")}"
  end
end

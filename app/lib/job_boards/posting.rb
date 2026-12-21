JobBoards::Posting = Data.define(:id, :title, :url, :company_name, :location, :department, :published_on, :pay, :text) do
  def initialize(id:, title:, url:, company_name: nil, location: "", department: "", published_on: nil, pay: nil, text: "")
    super(id: id.to_s, title: title.to_s.squish, url:, company_name: company_name.presence, location: location.to_s.squish,
          department: department.to_s, published_on:, pay: pay.presence, text: text.to_s)
  end

  def complete? = id.present? && title.present? && url.to_s.match?(JobBoards::WEB_URL)
end

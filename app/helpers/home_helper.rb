module HomeHelper
  def sponsorship_reasons(conference)
    [
      {title: "Featured on the job board", text: "Sponsors' Ruby roles are featured at the top of our job board."},
      {title: "In the room at #{conference.venue}", text: "Your engineers meet candidates in person at the conference on #{l(conference.starts_on, format: :long_month_day_year)}."},
      {title: "Known to Ruby developers", text: "Your logo is on our website and printed materials, and we name you on stage."}
    ]
  end
end

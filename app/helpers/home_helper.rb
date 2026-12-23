module HomeHelper
  def sponsorship_reasons(conference)
    [
      {title: "First on the job board", text: "Sponsors' roles are listed above all others."},
      {title: "In the room at #{conference.venue}", text: "Your engineers meet candidates in person at the conference on #{l(conference.starts_on, format: :long_month_day_year)}."},
      {title: "Known to Ruby developers", text: "Your logo is on our website and printed materials, and we name you on stage."}
    ]
  end
end

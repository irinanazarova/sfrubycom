module ApplicationHelper
  def account_page(user)
    return unless user

    user.recruiter ? ["Candidates", recruiting_candidates_path] : ["Profile", my_profile_path]
  end

  def clock_time(seconds) = Time.at(seconds).utc.strftime((seconds >= 1.hour) ? "%-H:%M:%S" : "%-M:%S")
end

module ApplicationHelper
  def clock_time(seconds) = Time.at(seconds).utc.strftime((seconds >= 1.hour) ? "%-H:%M:%S" : "%-M:%S")
end

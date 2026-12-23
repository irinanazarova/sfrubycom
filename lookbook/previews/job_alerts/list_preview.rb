module JobAlerts
  class ListPreview < ApplicationViewComponentPreview
    def default = render_with(alerts: [JobAlert.new(id: 1, board_query: "level=entry&worktype=remote"), JobAlert.new(id: 2, board_query: "")])
  end
end

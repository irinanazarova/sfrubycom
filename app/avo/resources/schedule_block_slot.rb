class Avo::Resources::ScheduleBlockSlot < Avo::BaseResource
  self.model_class = "ScheduleBlock::Slot"
  self.icon = "tabler/outline/clock"
  self.includes = [:schedule_block, :talk]
  self.default_sort_column = :starts_at

  def fields
    field :id, as: :id
    field :schedule_block, as: :belongs_to
    field :talk, as: :belongs_to, searchable: true
    field :starts_at, as: :date_time, timezone: AppConfig.time_zone
    field :position, as: :number, help: "The order of the talks in the block: lower comes first"
  end
end

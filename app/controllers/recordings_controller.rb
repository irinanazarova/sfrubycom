class RecordingsController < AdminController
  before_action :set_event, only: %i[edit update]
  before_action :set_known_names, only: :edit

  def index
    @events = Event.recordable.latest_first.includes(videos: :chapters)
  end

  def edit
    @recording_form = RecordingForm.of(@event)
  end

  def update
    @recording_form = RecordingForm.new(event: @event, **recording_params)

    if @recording_form.save
      redirect_to edit_recording_path(@event), notice: t(".saved", count: @recording_form.kept_talks.size)
    else
      set_known_names
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_event
    @event = Event.recordable.includes(videos: {chapters: {talk: {speakers: %i[person company]}}}, talks: [:video_chapter, {speakers: %i[person company]}]).find(params[:id])
  end

  def set_known_names
    @known_speakers = Person.includes(talk_speakers: :company).order(:name).map(&:latest_credit)
    @known_company_names = Company.order(:name).pluck(:name) | Company::Alias.pluck(:name)
  end

  def recording_params
    params.expect(recording: [:youtube_url, talks: [%i[talk_id start title speakers open_mic summary removed]]]).to_h.symbolize_keys
  end
end

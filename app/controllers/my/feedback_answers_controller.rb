class My::FeedbackAnswersController < My::BaseController
  def new
    @form = FeedbackAnswersForm.new(user: current_user)
  end

  def create
    @form = FeedbackAnswersForm.new(user: current_user, answers: answers_params.to_h)

    if @form.save
      redirect_to my_jobs_path, status: :see_other, notice: t("my.feedbacks.create.thanks")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def answers_params = params.expect(feedback_answers: Feedback::QUESTIONS.fetch(current_user.audience))
end

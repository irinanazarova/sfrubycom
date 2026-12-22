class My::AccountsController < My::BaseController
  def show
  end

  def destroy
    current_user.destroy!
    logout_user!
    redirect_to root_path, status: :see_other, notice: t(".deleted")
  end
end

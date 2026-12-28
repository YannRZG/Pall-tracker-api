class ProfilesController < ApplicationController
  before_action :authenticate_user!

  def show
    user = User.includes(company: :role).find(current_user.id)
  
    render json: {
      user: user.slice(
        :id, :first_name, :last_name, :email, :phone,
        :role, :company_id, :admin, :super_admin
      ),
      company: {
        id: user.company.id,
        name: user.company.name,
        role: {
          id: user.company.role.id,
          name: user.company.role.name
        }
      }
    }
  end   

  def update
    current_user.update!(profile_params)

    if current_user.admin? && params[:company]
      current_user.company.update!(
        params.require(:company).permit(:street, :zipcode, :country)
      )
    end

    render json: { user: current_user, company: current_user.company }
  end

  def update_password
    if current_user.update(password_params)
      render json: { success: true }
    else
      render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    params.require(:user).permit(:first_name, :last_name, :email, :phone)
  end

  def password_params
    params.require(:user).permit(:password, :password_confirmation)
  end

  def company_params
    params.require(:company).permit(:street, :zipcode, :country)
  end
end

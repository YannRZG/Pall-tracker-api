class SessionsController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :create ]

  def create
    user = User.authenticate_by(
      email: session_params[:email],
      password: session_params[:password]
    )

    return render json: { error: "Invalid credentials" }, status: :unauthorized unless user

    reset_session
    session[:user_id] = user.id
    Current.user = user

    user_with_company = User.includes(:company).find(user.id)

    render json: {
      user: user_with_company.as_json(
        only: [ :id, :email, :role, :company_id ],
        include: {
          company: {
            only: [ :id, :name ],
            include: {
              role: {
                only: [ :id, :name ]
              }
            }
          }
        }
      )
    }
  end

  def show
    user = User.includes(company: :role).find(current_user.id)

    render json: {
      user: user.as_json(
        only: [ :id, :email, :role, :company_id, :admin, :super_admin ],
        include: {
          company: {
            only: [ :id, :name ],
            include: {
              role: { only: [ :id, :name ] }
            }
          }
        }
      )
    }
  end

  def destroy
    reset_session
    head :no_content
  end

  private

  def session_params
    params.require(:user).permit(:email, :password)
  end
end

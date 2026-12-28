class RolesController < ApplicationController
  skip_before_action :authenticate_user!
  def index
    render json: Role.all
  end
end

class DebtsController < ApplicationController
  before_action :authenticate_user!

  def index
    company_role = current_user.company&.role
    Rails.logger.info "USER COMPANY ROLE 👉 #{company_role.inspect}"

    data = DebtDashboardService.new(current_user).call
    Rails.logger.info "DEBT DASHBOARD DATA 👉 #{data.inspect}"
    render json: data
  end
end

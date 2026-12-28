# app/controllers/company_directories_controller.rb
class CompanyDirectoriesController < ApplicationController
  before_action :authenticate_user!

  def show
    directory = current_user.company.company_directory

    render json: directory.as_json(
      include: {
        directory_entries: {
          include: {
            target_company: {
              only: [ :id, :name, :country ],
              include: { role: { only: [ :id, :code, :name ] } }
            },
            role: { only: [ :id, :code, :name ] }
          }
        }
      }
    )
  end
end

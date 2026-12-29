# app/controllers/directory_entries_controller.rb
class DirectoryEntriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_directory

  def index
    render json: @directory.directory_entries.as_json(
      include: {
        target_company: {
          only: [ :id, :name ],
          include: { role: { only: [ :id, :code ] } }
        },
        role: { only: [ :id, :code ] }
      }
    )
  end

  def create
    entry = @directory.directory_entries.new(directory_entry_params)

    if entry.target_company_id == @directory.company_id
      return render json: { error: "Impossible d'ajouter sa propre entreprise" }, status: :unprocessable_entity
    end

    if entry.save
      render json: entry, status: :created
    else
      render json: { errors: entry.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    entry = @directory.directory_entries.find(params[:id])
    entry.destroy
    head :no_content
  end

  private

  def set_directory
    @directory = current_user.company.company_directory
  end

  def directory_entry_params
    params.require(:directory_entry).permit(:target_company_id, :role_id)
  end
end

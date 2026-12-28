# app/controllers/notifications_controller.rb
class NotificationsController < ApplicationController
  before_action :set_notification, only: [ :mark_as_read ]

  # GET /notifications
  def index
    # Suppose que current_user.company existe
    company = current_user.company
    @notifications = Notification
                       .where(company: company)
                       .order(created_at: :desc)

    render json: @notifications.as_json(
      only: [ :id, :message, :palette_record_id, :read, :created_at ],
      include: { palette_record: { only: [ :id, :transport, :date, :week ] } }
    )
  end

  # POST /notifications/:id/mark_as_read
  def mark_as_read
    if @notification.update(read: true)
      render json: { success: true }
    else
      render json: { success: false, errors: @notification.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def set_notification
    @notification = Notification.find(params[:id])
    # Sécurité : s'assurer que la notification appartient à la company de l'utilisateur
    unless @notification.company == current_user.company
      render json: { error: "Accès refusé" }, status: :forbidden
    end
  end
end

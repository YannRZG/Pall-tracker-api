class DirectoryInvitationsController < ApplicationController
  before_action :authenticate_user!  # l’utilisateur doit être connecté
  before_action :set_invitation_by_token, only: [ :accept, :reject ]

  # GET /directory_invitations?sent=true OR ?received=true
  def index
    invitations = if params[:sent]
                    DirectoryInvitation.where(company: current_user.company)
    elsif params[:received]
                    DirectoryInvitation.where(email: current_user.email)
    else
                    DirectoryInvitation.none
    end

    render json: invitations.to_json(
      include: {
        role: { only: [ :id, :name, :code ] },
        company: {
          only: [ :id, :name ],
          include: { users: { only: [ :id, :email ], methods: [ :admin ] } }
        }
      }
    )
  end

  # POST /directory_invitations
  def create
    invitation = current_user.company.directory_invitations.create!(
      email: params[:email],
      role_id: params[:role_id],
      status: "pending",
      token: SecureRandom.hex(20)
    )

    # Mail juste informatif
    DirectoryInvitationMailer.invite_email(invitation).deliver_later

    render json: invitation, status: :created
  end

  # POST /directory_invitations/accept/:token
  def accept
    if current_user.email != @invitation.email
      render json: { message: "Vous n’êtes pas autorisé à accepter cette invitation" }, status: :forbidden
      return
    end

    if !@invitation.pending?
      render json: { message: "Invitation déjà traitée" }, status: :unprocessable_entity
      return
    end

    DirectoryEntry.find_or_create_by!(
      company_directory: @invitation.company.company_directory,
      target_company: current_user.company,
      role: @invitation.role
    )

    @invitation.update!(status: :accepted)
    render json: { message: "Invitation acceptée ✅" }, status: :ok
  end


  # POST /directory_invitations/reject/:token
  def reject
    if current_user.email != @invitation.email
      render json: { message: "Vous n’êtes pas autorisé à refuser cette invitation" }, status: :forbidden
      return
    end

    if !@invitation.pending?
      render json: { message: "Invitation déjà traitée" }, status: :unprocessable_entity
      return
    end

    @invitation.update!(status: :rejected)
    render json: { message: "Invitation refusée ❌" }, status: :ok
  end

  private

  def set_invitation_by_token
    @invitation = DirectoryInvitation.find_by!(token: params[:token])
  end
end

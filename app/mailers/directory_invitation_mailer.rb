class DirectoryInvitationMailer < ApplicationMailer
  default from: ENV["MAILJET_DEFAULT_FROM"] # à adapter

  # Envoie un mail à l'invité
  # @param invitation [DirectoryInvitation] l'invitation en cours
  def invite_email(invitation)
    @invitation = invitation
    @receiver_email = invitation.email
    @sender_company = invitation.company
    @role_name = invitation.role.name

    mail(
      to: @receiver_email,
      subject: "Vous avez été invité à rejoindre le répertoire de #{@sender_company.name}"
    )
  end
end

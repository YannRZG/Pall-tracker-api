# app/services/notify_directory_service.rb
class NotifyDirectoryService
  def initialize(palette_record)
    @palette_record = palette_record
  end

  def call
    companies_to_notify.each do |company|
      next unless company.company_directory

      company.company_directory.target_companies.each do |contact|
        Notification.create!(
          company: contact,
          palette_record: @palette_record,
          message: "Vous avez été ajouté au record TR-#{@palette_record.transport}."
        )
      end
    end
  end

  private

  def companies_to_notify
    [ @palette_record.shipper, @palette_record.carrier, @palette_record.recipient ].compact
  end
end

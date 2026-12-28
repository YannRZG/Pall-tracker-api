class PaletteRecordValidator
  def self.call(record:, user:)
    company = user.company

    role =
      if record.shipper_id == company.id
        "shipper"
      elsif record.carrier_id == company.id
        "carrier"
      elsif record.recipient_id == company.id
        "recipient"
      else
        raise "Entreprise non autorisée à valider ce record"
      end

    PaletteRecordValidation.create!(
      palette_record: record,
      company: company,
      user: user,
      role: role,
      validated_at: Time.current
    )

    record.lock_if_fully_validated!
  end
end

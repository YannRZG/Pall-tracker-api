class PaletteRecordsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_record, only: [ :show, :update, :validate ]

  # ----------------------
  # Index selon rôle
  # ----------------------
  def index
    company_id = current_user.company_id

    records = PaletteRecord
                .includes(:shipper, :carrier, :recipient, palette_record_validations: :company)
                .where(
                  "shipper_entry_id IN (SELECT id FROM directory_entries WHERE target_company_id = :id)
                   OR carrier_entry_id IN (SELECT id FROM directory_entries WHERE target_company_id = :id)
                   OR recipient_entry_id IN (SELECT id FROM directory_entries WHERE target_company_id = :id)",
                  id: company_id
                )
                .order(date: :desc)

    render json: records.as_json(
      methods: [ :loading_debt, :delivery_debt, :status ],
      include: {
        shipper: { only: [ :id, :name ] },
        carrier: { only: [ :id, :name ] },
        recipient: { only: [ :id, :name ] },
        palette_record_validations: { only: [ :role, :validated_at ], include: :company }
      }
    )
  end

  # ----------------------
  # Show
  # ----------------------
  def show
    render json: @record.as_json(
      include: {
        shipper: {},
        carrier: {},
        recipient: {},
        palette_record_validations: { include: :company }
      }
    )
  end

  # ----------------------
  # Création record + validations
  # ----------------------
  def create
    creator = current_user.company
    directory = creator.company_directory

    # Affecte les DirectoryEntries
    shipper_entry   = directory.directory_entries.find_by(target_company: directory.target_companies.find { |c| c.role.code == "shipper" })
    carrier_entry   = directory.directory_entries.find_by(target_company: directory.target_companies.find { |c| c.role.code == "carrier" })
    recipient_entry = directory.directory_entries.find_by(target_company: directory.target_companies.find { |c| c.role.code == "recipient" })

    record = PaletteRecord.new(palette_params)
    record.user = current_user
    record.creator_company = creator
    record.shipper_entry   = shipper_entry
    record.carrier_entry   = carrier_entry
    record.recipient_entry = recipient_entry
    record.status = "draft"

    if record.save
      [ shipper_entry, carrier_entry, recipient_entry ].each do |entry|
        next unless entry&.target_company&.users&.any?

        PaletteRecordValidation.create!(
          palette_record: record,
          company: entry.target_company,
          user: entry.target_company.users.first,
          role: entry.target_company.role.code,
          validated_at: nil
        )

        # TODO: envoyer email / notification aux utilisateurs
      end

      render json: record, status: :created
    else
      render json: { errors: record.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # ----------------------
  # Mise à jour
  # ----------------------
  def update
    unless @record.editable_by?(current_user)
      return render json: { error: "Modification interdite pour ce statut" }, status: :forbidden
    end

    safe_params = palette_params.dup
    if @record.pending?
      safe_params.except!(:delivered, :returned)
    elsif @record.delivered? || @record.closed?
      safe_params = {}
    end

    if @record.update(safe_params)
      render json: @record.as_json(methods: [ :loading_debt, :delivery_debt, :status ]), status: :ok
    else
      render json: { errors: @record.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # ----------------------
  # Validation par rôle
  # ----------------------
  def validate
    company = current_user.company
    validation = @record.palette_record_validations.find_by(company: company)
    return render json: { error: "Action non autorisée" }, status: :forbidden unless validation

    validation.update!(validated_at: Time.current)
    @record.lock_if_fully_validated!

    render json: {
      status: @record.status,
      validations: @record.palette_record_validations.as_json(only: [ :company_id, :role, :validated_at ])
    }
  end

  private

  def set_record
    @record = PaletteRecord.find(params[:id])
  end

  def palette_params
    params.require(:palette_record).permit(
      :week, :date, :rendered, :loaded, :delivered, :returned,
      :transport, :loading_point, :delivery_point, :comment
    )
  end
end

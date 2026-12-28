class CompaniesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_company
  before_action :ensure_company_access

  # GET /companies/:id/dashboard
  def dashboard
    company_id = @company.id

    # On récupère tous les records où cette company est impliquée
    records = PaletteRecord
                .where("shipper_id = :cid OR carrier_id = :cid OR recipient_id = :cid", cid: company_id)
                .includes(:shipper, :carrier, :recipient, :palette_record_validations)
                .order(week: :desc)

    # Calcul des KPI pour cette company seulement
    loading_debt_total = records.sum do |r|
      if r.shipper_id == company_id
        r.loading_debt.to_i
      elsif r.carrier_id == company_id
        r.loaded.to_i - r.rendered.to_i
      else
        0
      end
    end

    delivery_debt_total = records.sum do |r|
      if r.carrier_id == company_id
        r.returned.to_i - r.delivered.to_i
      elsif r.recipient_id == company_id
        r.delivery_debt.to_i
      else
        0
      end
    end

    total_debt = loading_debt_total + delivery_debt_total

    render json: {
      company: {
        id: @company.id,
        name: @company.name,
        role: @company.role&.name,
        users: @company.users
      },
      stats: {
        loading_debt: loading_debt_total,
        delivery_debt: delivery_debt_total,
        total_debt: total_debt,
        transports_count: records.count
      },
      records: records.map do |r|
        r.as_json(
          only: [ :id, :week, :date, :transport, :loaded, :rendered, :delivered, :returned, :comment ],
          include: {
            shipper:   { only: [ :id, :name, :role ] },
            carrier:   { only: [ :id, :name, :role ] },
            recipient: { only: [ :id, :name, :role ] }
          }
        ).merge(
          loading_debt: r.loading_debt,
          delivery_debt: r.delivery_debt,
          validations: r.palette_record_validations.map { |v| { role: v.role, validated_at: v.validated_at } }
        )
      end
    }
  end


  private

  def set_company
    @company = Company.find(params[:id])
  end

  def ensure_company_access
    # 🔒 Sécurité : l'utilisateur ne peut accéder qu'à sa company ou si admin
    return if current_user.admin?
    return if @company.users.exists?(id: current_user.id)

    render json: { error: "Accès interdit à cette entreprise" }, status: :forbidden
  end
end

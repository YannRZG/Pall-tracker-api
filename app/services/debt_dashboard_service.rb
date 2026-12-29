class DebtDashboardService
  def initialize(user)
    @user = user
    @company = user.company
    @role_code = @company.role&.code
  end

  def call
    case @role_code
    when "shipper"   then debt_for_shipper
    when "carrier"   then debt_for_carrier
    when "recipient" then debt_for_recipient
    when "admin"     then debt_for_admin
    else { owed_by_me: [], owed_to_me: [] }
    end
  end

  private

  # ----------------------
  # Calcul générique pour regrouper les dettes
  # ----------------------
  def compute_debts(records, rules)
    owed_by_me = Hash.new { |h, k| h[k] = { company_id: nil, company_name: nil, debt_type: nil, total_debt: 0, transports_count: 0 } }
    owed_to_me = Hash.new { |h, k| h[k] = { company_id: nil, company_name: nil, debt_type: nil, total_debt: 0, transports_count: 0 } }

    records.each do |r|
      rules.each do |rule|
        company = r.send(rule[:company_method])
        next unless company

        key = [ company.id, rule[:debt_type] ]
        amount = rule[:amount_proc].call(r)
        next if amount.zero?

        target = rule[:owed_by_me] ? owed_by_me : owed_to_me

        target[key][:company_id] = company.id
        target[key][:company_name] = company.name
        target[key][:debt_type] = rule[:debt_type]
        target[key][:total_debt] += amount
        target[key][:transports_count] += 1
      end
    end

    { owed_by_me: owed_by_me.values, owed_to_me: owed_to_me.values }
  end

  # ----------------------
  # Shipper
  # ----------------------
  def debt_for_shipper
    records = PaletteRecord.for_shipper(@user)

    rules = [
      {
        company_method: :carrier,
        debt_type: :loading_debt,
        owed_to_me: true,
        amount_proc: ->(r) { r.loaded > r.rendered ? r.loaded - r.rendered : 0 }
      },
      {
        company_method: :carrier,
        debt_type: :loading_debt,
        owed_by_me: false,
        amount_proc: ->(r) { r.loaded < r.rendered ? r.rendered - r.loaded : 0 }
      }
    ]

    compute_debts(records, rules)
  end

  # ----------------------
  # Carrier
  # ----------------------
  def debt_for_carrier
    records = PaletteRecord.for_carrier(@user)

    rules = [
      # Chargement
      { company_method: :shipper, debt_type: :loading_debt, owed_by_me: true,  amount_proc: ->(r) { r.loaded > r.rendered ? r.loaded - r.rendered : 0 } },
      { company_method: :shipper, debt_type: :loading_debt, owed_by_me: false, amount_proc: ->(r) { r.loaded < r.rendered ? r.rendered - r.loaded : 0 } },
      # Livraison
      { company_method: :recipient, debt_type: :delivery_debt, owed_by_me: true,  amount_proc: ->(r) { r.returned > r.delivered ? r.returned - r.delivered : 0 } },
      { company_method: :recipient, debt_type: :delivery_debt, owed_by_me: false, amount_proc: ->(r) { r.returned < r.delivered ? r.delivered - r.returned : 0 } }
    ]

    compute_debts(records, rules)
  end

  # ----------------------
  # Recipient
  # ----------------------
  def debt_for_recipient
    records = PaletteRecord.for_recipient(@user)

    rules = [
      { company_method: :carrier, debt_type: :delivery_debt, owed_by_me: true,  amount_proc: ->(r) { r.returned < r.delivered ? r.delivered - r.returned : 0 } },
      { company_method: :carrier, debt_type: :delivery_debt, owed_by_me: false, amount_proc: ->(r) { r.returned > r.delivered ? r.returned - r.delivered : 0 } }
    ]

    compute_debts(records, rules)
  end

  # ----------------------
  # Admin
  # ----------------------
  def debt_for_admin
    records = PaletteRecord.where(company: @company)

    rules = [
      # Chargement
      { company_method: :carrier, debt_type: :loading_debt, owed_by_me: true,  amount_proc: ->(r) { r.loaded > r.rendered ? r.loaded - r.rendered : 0 } },
      { company_method: :carrier, debt_type: :loading_debt, owed_by_me: false, amount_proc: ->(r) { r.loaded < r.rendered ? r.rendered - r.loaded : 0 } },
      # Livraison
      { company_method: :recipient, debt_type: :delivery_debt, owed_by_me: true,  amount_proc: ->(r) { r.returned > r.delivered ? r.returned - r.delivered : 0 } },
      { company_method: :recipient, debt_type: :delivery_debt, owed_by_me: false, amount_proc: ->(r) { r.returned < r.delivered ? r.delivered - r.returned : 0 } }
    ]

    compute_debts(records, rules)
  end
end

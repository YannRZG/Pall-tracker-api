# ============================================================
# CLEAN
# ============================================================
puts "🧹 Nettoyage des données..."

PaletteRecord.destroy_all
PaletteRecordValidation.destroy_all
DirectoryInvitation.destroy_all
SignupRequest.destroy_all
User.destroy_all
CompanyDirectory.destroy_all
DirectoryEntry.destroy_all
Company.destroy_all
Role.destroy_all

puts "✅ Données nettoyées"

# ============================================================
# ROLES
# ============================================================
puts "🎭 Création des rôles..."

shipper_role   = Role.create!(name: "Shipper",   code: "shipper")
carrier_role   = Role.create!(name: "Carrier",   code: "carrier")
recipient_role = Role.create!(name: "Recipient", code: "recipient")

puts "✅ Rôles créés"

# ============================================================
# SUPER ADMIN (sans company)
# ============================================================
puts "👑 Création du super admin..."

User.create!(
  email: "superadmin@example.com",
  password: "password123",
  password_confirmation: "password123",
  super_admin: true,
  admin: false
)

puts "✅ Super admin créé"

# ============================================================
# COMPANIES (3 par rôle)
# ============================================================
puts "🏢 Création des companies..."

def create_companies(role, prefix)
  3.times.map do |i|
    Company.create!(
      name: "#{prefix} Company #{i + 1}",
      country: "France",
      role: role,
      approved: true
    )
  end
end

shippers   = create_companies(shipper_role, "Shipper")
carriers   = create_companies(carrier_role, "Carrier")
recipients = create_companies(recipient_role, "Recipient")

all_companies = shippers + carriers + recipients

puts "✅ Companies créées"

# ============================================================
# USERS (1 admin + 1 user par company)
# ============================================================
puts "👤 Création des utilisateurs..."

users_by_company = {}

all_companies.each do |company|
  admin = User.create!(
    email: "admin@#{company.name.parameterize}.com",
    password: "password123",
    password_confirmation: "password123",
    admin: true,
    company: company
  )

  user = User.create!(
    email: "user@#{company.name.parameterize}.com",
    password: "password123",
    password_confirmation: "password123",
    admin: false,
    company: company
  )

  users_by_company[company.id] = [ admin, user ]
end

puts "✅ Utilisateurs créés"

# ============================================================
# RÉPERTOIRES
# ============================================================
puts "📂 Création des répertoires..."

all_companies.each do |company|
  directory = CompanyDirectory.create!(company: company)

  # Chaque company liste toutes les autres companies dans son répertoire
  (all_companies - [ company ]).each do |target|
    DirectoryEntry.create!(
      company_directory: directory,
      target_company: target,
      role: target.role
    )
  end
end

# Garantir au moins un shipper, carrier et recipient dans chaque directory
all_companies.each do |company|
  directory = company.company_directory
  %w[shipper carrier recipient].each do |role_code|
    next if directory.target_companies.any? { |c| c.role.code == role_code }
    target = all_companies.find { |c| c.role.code == role_code && c != company }
    DirectoryEntry.create!(company_directory: directory, target_company: target, role: target.role) if target
  end
end

puts "✅ Répertoires créés"

# ============================================================
# INVITATIONS DIRECTORY
# ============================================================
puts "✉️ Création des invitations Directory..."

all_companies.each_with_index do |company, index|
  # On prend l'admin de la company
  sender = users_by_company[company.id].first

  # On sélectionne 3 targets différentes pour envoyer des invitations
  targets = (all_companies - [ company ]).sample(3)

  # Chaque invitation aura un status différent : pending, accepted, rejected
  statuses = %w[pending accepted rejected]

  targets.each_with_index do |target_company, i|
    invite = DirectoryInvitation.create!(
      company: company,
      email: users_by_company[target_company.id].first.email, # email du user cible
      role: target_company.role,
      status: statuses[i % statuses.length], # cycle pending -> accepted -> rejected
      token: SecureRandom.hex(20)
    )

    # Si l'invitation est acceptée, créer l'entrée dans le répertoire seulement si elle n'existe pas
    if invite.status == "accepted"
      DirectoryEntry.find_or_create_by!(
        company_directory: company.company_directory,
        target_company: target_company
      ) do |entry|
        entry.role = target_company.role
      end
    end

    puts "Invitation #{invite.status} de #{company.name} vers #{target_company.name} (#{invite.email})"
  end
end

puts "✅ Invitations créées avec différents statuts"


# ============================================================
# PALETTE RECORDS
# ============================================================
puts "📦 Création des PaletteRecords avec validations..."

def create_palette_record(creator, users_by_company, date_offset)
  directory = creator.company_directory

  shipper_entry   = directory.directory_entries.find { |e| e.target_company.role.code == "shipper" }
  carrier_entry   = directory.directory_entries.find { |e| e.target_company.role.code == "carrier" }
  recipient_entry = directory.directory_entries.find { |e| e.target_company.role.code == "recipient" }

  raise "Pas de DirectoryEntry pour shipper dans #{creator.name}" unless shipper_entry
  raise "Pas de DirectoryEntry pour carrier dans #{creator.name}" unless carrier_entry
  raise "Pas de DirectoryEntry pour recipient dans #{creator.name}" unless recipient_entry

  record = PaletteRecord.create!(
    user: creator.users.first,
    creator_company: creator,
    shipper_id: shipper_entry.target_company.id,
    carrier_id: carrier_entry.target_company.id,
    recipient_id: recipient_entry.target_company.id,
    shipper_entry: shipper_entry,
    carrier_entry: carrier_entry,
    recipient_entry: recipient_entry,
    week: (Date.today - date_offset.days).cweek,
    date: Date.today - date_offset.days,
    transport: "TR-#{SecureRandom.hex(3).upcase}",
    loaded: rand(20..40),
    rendered: rand(15..40),
    delivered: rand(20..40),
    returned: rand(15..40),
    comment: "Seed automatique",
    status: "draft"
  )

  [ shipper_entry.target_company, carrier_entry.target_company, recipient_entry.target_company ].each do |company|
    PaletteRecordValidation.create!(
      palette_record: record,
      company: company,
      user: users_by_company[company.id].first,
      role_id: company.role.id,
      validated_at: Time.current
    )
  end

  record
end

# ⚠️ Appel de la méthode pour créer les records
all_companies.each_with_index do |company, index|
  create_palette_record(company, users_by_company, index + 1)
end

puts "✅ PaletteRecords créés avec validations"
puts "✅ Seed terminé"

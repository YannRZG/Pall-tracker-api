FactoryBot.define do
  factory :notification do
    company { nil }
    palette_record { nil }
    message { "MyString" }
    read { false }
  end
end

FactoryBot.define do
  factory :directory_invitation do
    email { "MyString" }
    company { nil }
    role { nil }
    status { "MyString" }
    token { "MyString" }
  end
end

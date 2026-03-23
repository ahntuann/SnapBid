# db/seeds/test_single_user.rb
# Script để test seed 1 user lên production
# Chạy: RAILS_ENV=production bundle exec rails runner "load 'db/seeds/test_single_user.rb'"

puts "🔄 Testing seed 1 user to production..."

test_email = "test_prod_#{Time.current.to_i}@snapbid.local"

user = User.find_or_initialize_by(email: test_email)
user.name = "Test User #{Time.current.strftime('%Y-%m-%d %H:%M')}"
user.role = :user
user.password = "Test@12345"
user.password_confirmation = "Test@12345"
user.email_verified_at = Time.current
user.snapbid_coins = 100
user.is_seller = false

if user.save
  puts "✅ SUCCESS! User created:"
  puts "   Email: #{user.email}"
  puts "   ID: #{user.id}"
  puts "   Name: #{user.name}"
  puts "   Coins: #{user.snapbid_coins}"
  puts "   Created at: #{user.created_at}"
else
  puts "❌ FAILED! Errors:"
  user.errors.full_messages.each { |msg| puts "   - #{msg}" }
end

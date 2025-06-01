# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create sample users
puts "Creating sample users..."

user1 = User.create!(
  email: 'parent1@example.com',
  password: 'password123',
  first_name: 'Nguyễn',
  last_name: 'Thị Lan',
  location: 'Hà Nội',
  children_ages: [2, 5],
  parenting_goals: ['sleep_training', 'education'],
  preferences: { language: 'vi', notifications: true }
)

user2 = User.create!(
  email: 'parent2@example.com',
  password: 'password123',
  first_name: 'Trần',
  last_name: 'Văn Nam',
  location: 'Hồ Chí Minh',
  children_ages: [3],
  parenting_goals: ['nutrition', 'activities'],
  preferences: { language: 'vi', notifications: true }
)

user3 = User.create!(
  email: 'parent3@example.com',
  password: 'password123',
  first_name: 'Lê',
  last_name: 'Thị Mai',
  location: 'Hà Nội',
  children_ages: [1, 4],
  parenting_goals: ['health', 'sleep_training'],
  preferences: { language: 'vi', notifications: false }
)

puts "Created #{User.count} users"

# Create sample communities
puts "Creating sample communities..."

community1 = Community.create!(
  name: 'Sleep Training Hà Nội',
  description: 'Nhóm chia sẻ kinh nghiệm về việc rèn luyện giấc ngủ cho trẻ em tại Hà Nội',
  location: 'Hà Nội',
  category: 'sleep_training'
)

community2 = Community.create!(
  name: 'Dinh dưỡng cho trẻ',
  description: 'Thảo luận về chế độ dinh dưỡng phù hợp cho trẻ em các độ tuổi',
  location: 'Toàn quốc',
  category: 'nutrition'
)

community3 = Community.create!(
  name: 'Hoạt động giáo dục Hà Nội',
  description: 'Chia sẻ các hoạt động giáo dục vui chơi cho trẻ em tại Hà Nội',
  location: 'Hà Nội',
  category: 'education'
)

puts "Created #{Community.count} communities"

# Create community memberships
puts "Creating community memberships..."

CommunityMembership.create!(user: user1, community: community1)
CommunityMembership.create!(user: user1, community: community3)
CommunityMembership.create!(user: user2, community: community2)
CommunityMembership.create!(user: user3, community: community1)
CommunityMembership.create!(user: user3, community: community2)

puts "Created #{CommunityMembership.count} memberships"

# Create sample posts
puts "Creating sample posts..."

Post.create!(
  title: 'Làm thế nào để bé ngủ xuyên đêm?',
  content: 'Con mình 2 tuổi vẫn thức dậy nhiều lần trong đêm. Các mẹ có kinh nghiệm gì không ạ?',
  user: user1,
  community: community1
)

Post.create!(
  title: 'Thực đơn cho bé 3 tuổi',
  content: 'Mình đang tìm hiểu về thực đơn cân bằng dinh dưỡng cho bé 3 tuổi. Các bạn có thể chia sẻ kinh nghiệm không?',
  user: user2,
  community: community2
)

Post.create!(
  title: 'Hoạt động cuối tuần cho trẻ tại Hà Nội',
  content: 'Cuối tuần này muốn đưa con đi chơi ở Hà Nội. Các bạn có gợi ý địa điểm nào phù hợp cho trẻ 4-5 tuổi không?',
  user: user3,
  community: community3
)

puts "Created #{Post.count} posts"

# Create sample family events
puts "Creating sample family events..."

FamilyEvent.create!(
  title: 'Khám định kỳ cho bé',
  description: 'Đưa bé đi khám sức khỏe định kỳ',
  start_time: 1.week.from_now,
  end_time: 1.week.from_now + 2.hours,
  user: user1
)

FamilyEvent.create!(
  title: 'Sinh nhật bé',
  description: 'Tổ chức sinh nhật 3 tuổi cho con',
  start_time: 2.weeks.from_now,
  end_time: 2.weeks.from_now + 4.hours,
  user: user2
)

puts "Created #{FamilyEvent.count} family events"

# Create sample tasks
puts "Creating sample tasks..."

Task.create!(
  title: 'Mua tã cho bé',
  description: 'Mua tã size M cho bé',
  priority: 4,
  due_date: 2.days.from_now,
  user: user1
)

Task.create!(
  title: 'Chuẩn bị đồ chơi giáo dục',
  description: 'Mua sách và đồ chơi phát triển trí tuệ cho bé',
  priority: 3,
  due_date: 1.week.from_now,
  user: user2
)

puts "Created #{Task.count} tasks"

# Create sample marketplace items
puts "Creating sample marketplace items..."

MarketplaceItem.create!(
  title: 'Xe đẩy em bé Combi',
  description: 'Xe đẩy em bé hãng Combi, sử dụng 6 tháng, còn rất mới. Có thể gấp gọn dễ dàng.',
  price: 1500000,
  category: 'strollers',
  condition: 'like_new',
  user: user1
)

MarketplaceItem.create!(
  title: 'Bộ đồ chơi gỗ giáo dục',
  description: 'Bộ đồ chơi gỗ phát triển trí tuệ cho trẻ 2-5 tuổi. Gồm các khối hình học và bảng chữ cái.',
  price: 300000,
  category: 'toys',
  condition: 'good',
  user: user2
)

puts "Created #{MarketplaceItem.count} marketplace items"

puts "Sample data created successfully!"
puts "Users: #{User.count}"
puts "Communities: #{Community.count}"
puts "Posts: #{Post.count}"
puts "Family Events: #{FamilyEvent.count}"
puts "Tasks: #{Task.count}"
puts "Marketplace Items: #{MarketplaceItem.count}"

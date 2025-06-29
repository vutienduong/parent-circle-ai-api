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
puts "🌱 Seeding database..."

puts "Creating users..."
users = []

user1 = User.create!(
  email: 'parent1@example.com',
  password: 'password123',
  first_name: 'Minh',
  last_name: 'Nguyen',
  location: 'Hà Nội',
  children_ages: [2, 5],
  parenting_goals: ['education', 'health', 'social_skills'],
  preferences: { language: 'vi', notifications: true }
)
users << user1

user2 = User.create!(
  email: 'parent2@example.com',
  password: 'password123',
  first_name: 'Thu',
  last_name: 'Tran',
  location: 'TP.HCM',
  children_ages: [1, 3],
  parenting_goals: ['health', 'development'],
  preferences: { language: 'vi', notifications: true }
)
users << user2

user3 = User.create!(
  email: 'parent3@example.com',
  password: 'password123',
  first_name: 'Duc',
  last_name: 'Le',
  location: 'Đà Nẵng',
  children_ages: [4],
  parenting_goals: ['education', 'creativity'],
  preferences: { language: 'vi', notifications: false }
)
users << user3

puts "✅ Created #{users.count} users"

# Create sample communities
puts "Creating communities..."
communities = []

community1 = Community.create!(
  name: 'Mẹ bỉm sữa Hà Nội',
  description: 'Cộng đồng chia sẻ kinh nghiệm nuôi con cho các mẹ tại Hà Nội',
  category: 'local',
  location: 'Hà Nội',
  rules: ['Tôn trọng lẫn nhau', 'Không spam', 'Chia sẻ kinh nghiệm tích cực']
)
communities << community1

community2 = Community.create!(
  name: 'Dinh dưỡng cho trẻ',
  description: 'Thảo luận về dinh dưỡng, thực đơn và cách chế biến thức ăn cho trẻ',
  category: 'health',
  location: 'Toàn quốc',
  rules: ['Thông tin chính xác', 'Tham khảo ý kiến bác sĩ', 'Chia sẻ công thức healthy']
)
communities << community2

community3 = Community.create!(
  name: 'Giáo dục sớm',
  description: 'Phương pháp giáo dục sớm, phát triển trí tuệ và kỹ năng cho trẻ',
  category: 'education',
  location: 'Toàn quốc',
  rules: ['Phương pháp khoa học', 'Phù hợp với lứa tuổi', 'Không áp đặt']
)
communities << community3

puts "✅ Created #{communities.count} communities"

# Create community memberships
puts "Creating community memberships..."
memberships = []

users.each do |user|
  communities.sample(2).each do |community|
    membership = CommunityMembership.create!(
      user: user,
      community: community,
      joined_at: rand(30.days).seconds.ago
    )
    memberships << membership
  end
end

puts "✅ Created #{memberships.count} community memberships"

# Create sample posts
puts "Creating posts..."
posts = []

post_contents = [
  {
    title: 'Bé 2 tuổi biếng ăn, mẹ nào có kinh nghiệm?',
    content: 'Con mình 2 tuổi rồi mà vẫn rất biếng ăn. Mỗi bữa ăn đều phải đuổi theo cho ăn. Mẹ nào có cách nào hay không ạ?'
  },
  {
    title: 'Chia sẻ thực đơn ăn dặm cho bé 6 tháng',
    content: 'Mình vừa bắt đầu cho con ăn dặm được 1 tuần. Chia sẻ thực đơn và kinh nghiệm cho các mẹ cùng tham khảo nhé!'
  },
  {
    title: 'Phương pháp dạy con tự lập từ sớm',
    content: 'Mình đã áp dụng phương pháp Montessori để dạy con tự lập. Hiệu quả rất tốt, con 3 tuổi đã biết tự mặc quần áo, dọn đồ chơi.'
  },
  {
    title: 'Kinh nghiệm chọn sách cho trẻ 4-5 tuổi',
    content: 'Độ tuổi này con rất thích đọc sách. Mình đã chọn được một số bộ sách hay, phù hợp với lứa tuổi. Chia sẻ cho các mẹ tham khảo.'
  },
  {
    title: 'Cách xử lý khi con có cơn tức giận',
    content: 'Con mình 3 tuổi, gần đây hay có những cơn tức giận dữ dội. Mẹ nào có kinh nghiệm xử lý tình huống này không ạ?'
  }
]

post_contents.each_with_index do |content, index|
  post = Post.create!(
    title: content[:title],
    content: content[:content],
    user: users.sample,
    community: communities.sample
  )
  posts << post
end

puts "✅ Created #{posts.count} posts"

# Create sample family events
puts "Creating family events..."
events = []

event_data = [
  {
    title: 'Khám định kỳ cho bé',
    description: 'Lịch khám sức khỏe định kỳ tại bệnh viện Nhi',
    category: 'health',
    start_time: 3.days.from_now,
    end_time: 3.days.from_now + 2.hours
  },
  {
    title: 'Sinh nhật bé yêu',
    description: 'Tổ chức sinh nhật 3 tuổi cho con',
    category: 'celebration',
    start_time: 7.days.from_now,
    end_time: 7.days.from_now + 4.hours
  },
  {
    title: 'Đi chơi công viên',
    description: 'Dắt con đi chơi công viên Thống Nhất',
    category: 'recreation',
    start_time: 2.days.from_now,
    end_time: 2.days.from_now + 3.hours
  },
  {
    title: 'Học múa cho bé',
    description: 'Lớp học múa dành cho trẻ em',
    category: 'education',
    start_time: 5.days.from_now,
    end_time: 5.days.from_now + 1.hour
  }
]

event_data.each do |data|
  event = FamilyEvent.create!(
    title: data[:title],
    description: data[:description],
    category: data[:category],
    start_time: data[:start_time],
    end_time: data[:end_time],
    user: users.sample
  )
  events << event
end

puts "✅ Created #{events.count} family events"

# Create sample tasks
puts "Creating tasks..."
tasks = []

task_data = [
  {
    title: 'Mua tã cho bé',
    description: 'Mua tã size M cho bé, loại tốt và không gây dị ứng',
    category: 'shopping',
    priority: 4,
    due_date: 2.days.from_now,
    completed: false
  },
  {
    title: 'Chuẩn bị đồ chơi giáo dục',
    description: 'Mua sắm đồ chơi phát triển trí tuệ cho bé 3 tuổi',
    category: 'education',
    priority: 3,
    due_date: 5.days.from_now,
    completed: false
  },
  {
    title: 'Đăng ký lớp học bơi',
    description: 'Tìm hiểu và đăng ký lớp học bơi cho trẻ em',
    category: 'education',
    priority: 2,
    due_date: 10.days.from_now,
    completed: false
  },
  {
    title: 'Nấu cháo dinh dưỡng',
    description: 'Nấu cháo với rau củ và thịt cho bé ăn dặm',
    category: 'cooking',
    priority: 5,
    due_date: 1.day.from_now,
    completed: true
  },
  {
    title: 'Dọn dẹp phòng của bé',
    description: 'Sắp xếp lại đồ chơi và sách vở trong phòng',
    category: 'household',
    priority: 3,
    due_date: 3.days.from_now,
    completed: true
  }
]

task_data.each do |data|
  task = Task.create!(
    title: data[:title],
    description: data[:description],
    category: data[:category],
    priority: data[:priority],
    due_date: data[:due_date],
    completed: data[:completed],
    user: users.sample
  )
  tasks << task
end

puts "✅ Created #{tasks.count} tasks"

# Create sample marketplace items
puts "Creating marketplace items..."
items = []

item_data = [
  {
    title: 'Xe đẩy em bé cao cấp',
    description: 'Xe đẩy cho bé từ 0-3 tuổi, còn mới 95%, có đầy đủ phụ kiện',
    price: 1500000,
    category: 'furniture',
    condition: 'like_new',
    images: ['stroller1.jpg', 'stroller2.jpg']
  },
  {
    title: 'Bộ sách tranh cho trẻ em',
    description: 'Bộ 20 cuốn sách tranh song ngữ Việt-Anh, phù hợp cho bé 2-5 tuổi',
    price: 350000,
    category: 'books',
    condition: 'good',
    images: ['books1.jpg']
  },
  {
    title: 'Đồ chơi xếp hình Lego',
    description: 'Bộ Lego Duplo cho bé từ 1-3 tuổi, còn đầy đủ chi tiết',
    price: 800000,
    category: 'toys',
    condition: 'like_new',
    images: ['lego1.jpg', 'lego2.jpg']
  },
  {
    title: 'Quần áo trẻ em size 2-3 tuổi',
    description: 'Lô quần áo cho bé trai 2-3 tuổi, 15 bộ, chất liệu cotton mềm mại',
    price: 450000,
    category: 'clothes',
    condition: 'good',
    images: ['clothes1.jpg']
  },
  {
    title: 'Ghế ăn dặm cho bé',
    description: 'Ghế ăn dặm có thể điều chỉnh độ cao, chất liệu an toàn cho bé',
    price: 900000,
    category: 'furniture',
    condition: 'like_new',
    images: ['highchair1.jpg']
  }
]

item_data.each do |data|
  item = MarketplaceItem.create!(
    title: data[:title],
    description: data[:description],
    price: data[:price],
    category: data[:category],
    condition: data[:condition],
    available: true,
    images: data[:images],
    user: users.sample
  )
  items << item
end

puts "✅ Created #{items.count} marketplace items"

# Create chat messages
puts "Creating chat messages..."
messages = []

chat_data = [
  {
    content: 'Xin chào! Tôi cần tư vấn về chế độ ăn cho bé 6 tháng tuổi.',
    role: 'user'
  },
  {
    content: 'Chào bạn! Ở 6 tháng tuổi, bé có thể bắt đầu ăn dặm. Bạn nên bắt đầu với các loại thức ăn mềm như cháo, rau củ nghiền. Tôi có thể gợi ý một số thực đơn cụ thể cho bé nhé!',
    role: 'assistant'
  },
  {
    content: 'Con tôi 3 tuổi rồi mà vẫn chưa biết nói rõ, có vấn đề gì không?',
    role: 'user'
  },
  {
    content: 'Mỗi trẻ có tốc độ phát triển ngôn ngữ khác nhau. Ở 3 tuổi, bé thường có thể nói được 200-1000 từ. Bạn nên khuyến khích con nói nhiều hơn bằng cách đọc sách, hát, và trò chuyện thường xuyên. Nếu lo lắng, hãy tham khảo ý kiến bác sĩ nhi khoa.',
    role: 'assistant'
  }
]

chat_data.each_with_index do |data, index|
  message = ChatMessage.create!(
    content: data[:content],
    role: data[:role],
    user: users[index % users.length]
  )
  messages << message
end

puts "✅ Created #{messages.count} chat messages"

puts "🎉 Database seeded successfully!"
puts "📊 Summary:"
puts "   - Users: #{User.count}"
puts "   - Communities: #{Community.count}"
puts "   - Posts: #{Post.count}"
puts "   - Family Events: #{FamilyEvent.count}"
puts "   - Tasks: #{Task.count}"
puts "   - Marketplace Items: #{MarketplaceItem.count}"
puts "   - Chat Messages: #{ChatMessage.count}"
puts "   - Community Memberships: #{CommunityMembership.count}"
puts ""
puts "🔑 Test accounts:"
puts "   - parent1@example.com / password123"
puts "   - parent2@example.com / password123"
puts "   - parent3@example.com / password123"

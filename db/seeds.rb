# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Clear existing data
puts "🧹 Cleaning existing data..."
CommunityMembership.destroy_all
ChatMessage.destroy_all
Post.destroy_all
MarketplaceItem.destroy_all
FamilyEvent.destroy_all
Task.destroy_all
Community.destroy_all
User.destroy_all

puts "🌱 Seeding database..."

# Create users
puts "Creating users..."
users = []

user1 = User.find_or_create_by!(email: 'parent1@example.com') do |user|
  user.password = 'password123'
  user.first_name = 'Minh'
  user.last_name = 'Nguyen'
  user.location = 'Hà Nội'
  user.children_ages = [2, 5]
  user.parenting_goals = ['education', 'health', 'social_skills']
  user.preferences = { language: 'vi', notifications: true }
end
users << user1

user2 = User.find_or_create_by!(email: 'parent2@example.com') do |user|
  user.password = 'password123'
  user.first_name = 'Thu'
  user.last_name = 'Tran'
  user.location = 'TP.HCM'
  user.children_ages = [1, 3]
  user.parenting_goals = ['health', 'development']
  user.preferences = { language: 'vi', notifications: true }
end
users << user2

user3 = User.find_or_create_by!(email: 'parent3@example.com') do |user|
  user.password = 'password123'
  user.first_name = 'Duc'
  user.last_name = 'Le'
  user.location = 'Đà Nẵng'
  user.children_ages = [4]
  user.parenting_goals = ['education', 'creativity']
  user.preferences = { language: 'vi', notifications: false }
end
users << user3

# Create test user
newuser = User.find_or_create_by!(email: 'newuser@example.com') do |user|
  user.password = 'password123'
  user.first_name = 'Test'
  user.last_name = 'User'
  user.location = 'TP.HCM'
  user.children_ages = [3, 6]
  user.parenting_goals = ['education', 'health', 'social_skills', 'creativity']
  user.preferences = { language: 'vi', notifications: true }
end
users << newuser

# Create more users for realistic data
additional_users = [
  { email: 'mai.pham@example.com', first_name: 'Mai', last_name: 'Phạm', location: 'Hà Nội' },
  { email: 'hung.tran@example.com', first_name: 'Hùng', last_name: 'Trần', location: 'TP.HCM' },
  { email: 'linh.vo@example.com', first_name: 'Linh', last_name: 'Võ', location: 'Đà Nẵng' },
  { email: 'nam.le@example.com', first_name: 'Nam', last_name: 'Lê', location: 'Cần Thơ' },
  { email: 'hoa.nguyen@example.com', first_name: 'Hoa', last_name: 'Nguyễn', location: 'Hải Phòng' }
]

additional_users.each do |user_data|
  user = User.find_or_create_by!(email: user_data[:email]) do |u|
    u.password = 'password123'
    u.first_name = user_data[:first_name]
    u.last_name = user_data[:last_name]
    u.location = user_data[:location]
    u.children_ages = [rand(1..6), rand(1..6)].uniq
    u.parenting_goals = ['education', 'health'].sample(rand(1..3))
    u.preferences = { language: 'vi', notifications: [true, false].sample }
  end
  users << user
end

puts "✅ Created #{users.count} users"

# Create 50+ diverse communities
puts "Creating 50+ communities..."
communities = []

communities_data = [
  # Local communities
  { name: 'Mẹ bỉm sữa Hà Nội', description: 'Cộng đồng chia sẻ kinh nghiệm nuôi con cho các mẹ tại Hà Nội', category: 'general', location: 'Hà Nội' },
  { name: 'Mẹ bỉm sữa TP.HCM', description: 'Cộng đồng mẹ và bé tại TP.HCM', category: 'general', location: 'TP.HCM' },
  { name: 'Mẹ bỉm sữa Đà Nẵng', description: 'Cộng đồng mẹ bỉm sữa miền Trung', category: 'general', location: 'Đà Nẵng' },
  { name: 'Mẹ bỉm sữa Cần Thơ', description: 'Cộng đồng mẹ bỉm sữa miền Tây', category: 'general', location: 'Cần Thơ' },
  { name: 'Mẹ bỉm sữa Hải Phòng', description: 'Cộng đồng mẹ bỉm sữa Hải Phòng', category: 'general', location: 'Hải Phòng' },
  
  # Health & Nutrition
  { name: 'Dinh dưỡng cho trẻ 0-1 tuổi', description: 'Chuyên về dinh dưỡng và ăn dặm cho trẻ nhỏ', category: 'health', location: 'Toàn quốc' },
  { name: 'Dinh dưỡng cho trẻ 1-3 tuổi', description: 'Dinh dưỡng và thực đơn cho trẻ mẫu giáo', category: 'health', location: 'Toàn quốc' },
  { name: 'Dinh dưỡng cho trẻ 3-6 tuổi', description: 'Dinh dưỡng cho trẻ mầm non', category: 'health', location: 'Toàn quốc' },
  { name: 'Bé ăn dặm kiểu Nhật (BLW)', description: 'Phương pháp Baby Led Weaning', category: 'health', location: 'Toàn quốc' },
  { name: 'Bé biếng ăn - Giải pháp', description: 'Chia sẻ cách khắc phục biếng ăn', category: 'health', location: 'Toàn quốc' },
  { name: 'Sức khỏe trẻ em', description: 'Theo dõi và chăm sóc sức khỏe trẻ', category: 'health', location: 'Toàn quốc' },
  { name: 'Tăng cân cho bé', description: 'Phương pháp tăng cân an toàn cho trẻ', category: 'health', location: 'Toàn quốc' },
  
  # Education
  { name: 'Giáo dục sớm 0-3 tuổi', description: 'Phương pháp giáo dục sớm cho trẻ nhỏ', category: 'education', location: 'Toàn quốc' },
  { name: 'Giáo dục Montessori', description: 'Áp dụng phương pháp Montessori', category: 'education', location: 'Toàn quốc' },
  { name: 'Dạy con tự lập', description: 'Rèn luyện tính tự lập cho trẻ', category: 'education', location: 'Toàn quốc' },
  { name: 'Học tiếng Anh cho bé', description: 'Phương pháp dạy tiếng Anh sớm', category: 'education', location: 'Toàn quốc' },
  { name: 'Toán tư duy cho trẻ', description: 'Phát triển tư duy logic và toán học', category: 'education', location: 'Toàn quốc' },
  { name: 'Đọc sách cùng con', description: 'Xây dựng thói quen đọc sách', category: 'education', location: 'Toàn quốc' },
  { name: 'Kỹ năng sống cho trẻ', description: 'Dạy con các kỹ năng sống cần thiết', category: 'education', location: 'Toàn quốc' },
  { name: 'Chuẩn bị vào lớp 1', description: 'Hỗ trợ con chuẩn bị vào tiểu học', category: 'education', location: 'Toàn quốc' },
  
  # Activities & Development
  { name: 'Hoạt động vui chơi trong nhà', description: 'Ý tưởng vui chơi tại nhà cho bé', category: 'activities', location: 'Toàn quốc' },
  { name: 'Hoạt động ngoài trời', description: 'Gợi ý hoạt động ngoài trời cho gia đình', category: 'activities', location: 'Toàn quốc' },
  { name: 'Du lịch cùng con', description: 'Kinh nghiệm du lịch với trẻ nhỏ', category: 'activities', location: 'Toàn quốc' },
  { name: 'Thể thao cho trẻ em', description: 'Các môn thể thao phù hợp với trẻ', category: 'activities', location: 'Toàn quốc' },
  { name: 'Âm nhạc cho bé', description: 'Âm nhạc và phát triển trí tuệ', category: 'activities', location: 'Toàn quốc' },
  { name: 'Hội họa và sáng tạo', description: 'Phát triển khả năng sáng tạo qua hội họa', category: 'activities', location: 'Toàn quốc' },
  { name: 'Làm đồ chơi handmade', description: 'Tự làm đồ chơi cho con', category: 'activities', location: 'Toàn quốc' },
  
  # Psychology & Behavior
  { name: 'Tâm lý trẻ em 0-3 tuổi', description: 'Hiểu tâm lý và hành vi trẻ nhỏ', category: 'health', location: 'Toàn quốc' },
  { name: 'Tâm lý trẻ em 3-6 tuổi', description: 'Tâm lý trẻ mầm non', category: 'health', location: 'Toàn quốc' },
  { name: 'Kỷ luật tích cực', description: 'Áp dụng phương pháp kỷ luật tích cực', category: 'education', location: 'Toàn quốc' },
  { name: 'Xử lý cơn giận của trẻ', description: 'Cách đối phó với cơn giận dữ', category: 'health', location: 'Toàn quốc' },
  { name: 'Phát triển cảm xúc cho bé', description: 'Dạy con quản lý cảm xúc', category: 'education', location: 'Toàn quốc' },
  { name: 'Tăng động - Giảm chú ý (ADHD)', description: 'Hỗ trợ trẻ ADHD', category: 'health', location: 'Toàn quốc' },
  
  # Shopping & Marketplace
  { name: 'Mua bán đồ cho bé Hà Nội', description: 'Mua bán đồ dùng trẻ em tại Hà Nội', category: 'general', location: 'Hà Nội' },
  { name: 'Mua bán đồ cho bé TP.HCM', description: 'Mua bán đồ dùng trẻ em tại TP.HCM', category: 'general', location: 'TP.HCM' },
  { name: 'Đồ chơi second-hand', description: 'Mua bán đồ chơi đã qua sử dụng', category: 'general', location: 'Toàn quốc' },
  { name: 'Quần áo trẻ em second-hand', description: 'Mua bán quần áo trẻ em', category: 'general', location: 'Toàn quốc' },
  { name: 'Đồ dùng mẹ và bé', description: 'Trao đổi đồ dùng cho mẹ và bé', category: 'general', location: 'Toàn quốc' },
  
  # Special needs & challenges
  { name: 'Bé sinh non', description: 'Hỗ trợ gia đình có bé sinh non', category: 'health', location: 'Toàn quốc' },
  { name: 'Trẻ khuyết tật', description: 'Cộng đồng hỗ trợ trẻ khuyết tật', category: 'health', location: 'Toàn quốc' },
  { name: 'Tự kỷ - Autism', description: 'Hỗ trợ gia đình có con tự kỷ', category: 'health', location: 'Toàn quốc' },
  { name: 'Chậm phát triển ngôn ngữ', description: 'Hỗ trợ trẻ chậm nói', category: 'health', location: 'Toàn quốc' },
  
  # Parenting styles
  { name: 'Cha mẹ đơn thân', description: 'Cộng đồng cha mẹ đơn thân', category: 'general', location: 'Toàn quốc' },
  { name: 'Gia đình đông con', description: 'Kinh nghiệm nuôi nhiều con', category: 'general', location: 'Toàn quốc' },
  { name: 'Bà nội - bà ngoại', description: 'Vai trò của ông bà trong nuôi con', category: 'general', location: 'Toàn quốc' },
  { name: 'Mẹ bỉm sữa làm việc', description: 'Cân bằng công việc và nuôi con', category: 'general', location: 'Toàn quốc' },
  { name: 'Mẹ ở nhà toàn thời gian', description: 'Cộng đồng mẹ full-time', category: 'general', location: 'Toàn quốc' },
  
  # Age specific
  { name: 'Mẹ con 0-6 tháng', description: 'Cộng đồng mẹ có con sơ sinh', category: 'general', location: 'Toàn quốc' },
  { name: 'Mẹ con 6-12 tháng', description: 'Giai đoạn bắt đầu ăn dặm', category: 'general', location: 'Toàn quốc' },
  { name: 'Mẹ con 1-2 tuổi', description: 'Giai đoạn bé tập đi', category: 'general', location: 'Toàn quốc' },
  { name: 'Mẹ con 2-3 tuổi', description: 'Giai đoạn terrible two', category: 'general', location: 'Toàn quốc' },
  { name: 'Mẹ con 3-4 tuổi', description: 'Chuẩn bị vào mầm non', category: 'general', location: 'Toàn quốc' },
  { name: 'Mẹ con 4-5 tuổi', description: 'Giai đoạn chuẩn bị vào lớp 1', category: 'general', location: 'Toàn quốc' },
  { name: 'Mẹ con trên 5 tuổi', description: 'Trẻ đã đi học', category: 'general', location: 'Toàn quốc' },
  
  # Lifestyle
  { name: 'Sống xanh cùng con', description: 'Lối sống thân thiện môi trường', category: 'general', location: 'Toàn quốc' },
  { name: 'Tự nấu ăn cho gia đình', description: 'Chia sẻ công thức nấu ăn', category: 'nutrition', location: 'Toàn quốc' },
  { name: 'Tiết kiệm chi phí nuôi con', description: 'Mẹo tiết kiệm trong nuôi con', category: 'general', location: 'Toàn quốc' }
]

communities_data.each do |community_data|
  community = Community.create!(
    name: community_data[:name],
    description: community_data[:description],
    category: community_data[:category],
    location: community_data[:location]
  )
  communities << community
end

puts "✅ Created #{communities.count} communities"

# Create community memberships (each user joins 5-15 random communities)
puts "Creating community memberships..."
memberships = []

users.each do |user|
  # Each user joins a random number of communities
  communities_to_join = communities.sample(rand(5..15))
  
  communities_to_join.each do |community|
    membership = CommunityMembership.find_or_create_by!(
      user: user,
      community: community
    ) do |m|
      m.joined_at = rand(365.days).seconds.ago
    end
    memberships << membership
  end
end

puts "✅ Created #{memberships.count} community memberships"

# Create posts for realistic engagement
puts "Creating posts..."
posts = []

post_templates = [
  { title: 'Bé #{age} #{gender} #{problem}', content: 'Mẹ nào có kinh nghiệm #{solution} không ạ? Con mình #{situation}. Cảm ơn các mẹ!' },
  { title: 'Chia sẻ cách #{method}', content: 'Mình đã thử #{method} và thấy hiệu quả với con. #{result}. Hy vọng có ích cho các mẹ!' },
  { title: 'Hỏi về #{topic}', content: 'Mẹ nào biết về #{topic} không ạ? Mình đang #{concern} và cần lời khuyên từ các mẹ.' },
  { title: 'Review #{product}', content: 'Mình vừa mua #{product} cho con. #{review}. Có mẹ nào đã dùng chưa?' }
]

ages = ['6 tháng', '1 tuổi', '2 tuổi', '3 tuổi', '4 tuổi', '5 tuổi']
genders = ['trai', 'gái']
problems = ['biếng ăn', 'thức đêm', 'quấy khóc', 'chậm nói', 'hay ốm']
solutions = ['cho ăn ngon', 'ngủ ngon', 'an thần', 'kích thích nói', 'tăng sức đề kháng']
situations = ['từ nhỏ đã vậy', 'mới gần đây thôi', 'đã thử nhiều cách']
methods = ['cho ăn dặm BLW', 'dạy con tự lập', 'kỷ luật tích cực', 'đọc sách cùng con']
results = ['Con ăn ngon hơn', 'Con ngoan hơn', 'Con phát triển tốt', 'Cả nhà vui vẻ hơn']
topics = ['vaccine', 'sữa công thức', 'trường mầm non', 'đồ chơi giáo dục']
concerns = ['băn khoăn', 'lo lắng', 'chưa hiểu rõ', 'muốn tìm hiểu thêm']
products = ['xe đẩy', 'ghế ăn dặm', 'sách tranh', 'đồ chơi gỗ']
reviews = ['Chất lượng tốt, con rất thích', 'Giá hợp lý, đáng mua', 'Thiết kế đẹp nhưng hơi đắt']

150.times do
  template = post_templates.sample
  age = ages.sample
  gender = genders.sample
  problem = problems.sample
  solution = solutions.sample
  situation = situations.sample
  method = methods.sample
  result = results.sample
  topic = topics.sample
  concern = concerns.sample
  product = products.sample
  review = reviews.sample
  
  title = template[:title].gsub('#{age}', age).gsub('#{gender}', gender).gsub('#{problem}', problem).gsub('#{method}', method).gsub('#{topic}', topic).gsub('#{product}', product)
  content = template[:content].gsub('#{solution}', solution).gsub('#{situation}', situation).gsub('#{method}', method).gsub('#{result}', result).gsub('#{topic}', topic).gsub('#{concern}', concern).gsub('#{product}', product).gsub('#{review}', review)
  
  post = Post.create!(
    title: title,
    content: content,
    user: users.sample,
    community: communities.sample,
    created_at: rand(180.days).seconds.ago
  )
  posts << post
end

puts "✅ Created #{posts.count} posts"

# Create family events
puts "Creating family events..."
events = []

event_templates = [
  'Khám định kỳ cho bé', 'Sinh nhật bé yêu', 'Đi chơi công viên', 'Học #{skill}',
  'Họp phụ huynh', 'Du lịch gia đình', 'Tiêm vaccine', 'Đi siêu thị',
  'Thăm ông bà', 'Dự sinh nhật bạn', 'Đi xem phim', 'Học bơi'
]

skills = ['piano', 'múa', 'vẽ', 'tiếng Anh', 'toán', 'thể dục']

users.each do |user|
  rand(3..8).times do
    skill = skills.sample
    title = event_templates.sample.gsub('#{skill}', skill)
    
    start_time = rand(30.days).seconds.from_now
    duration = [1, 2, 3, 4].sample.hours
    
    event = FamilyEvent.create!(
      title: title,
      description: "#{title} - Ghi chú quan trọng cho gia đình",
      start_time: start_time,
      end_time: start_time + duration,
      user: user
    )
    events << event
  end
end

puts "✅ Created #{events.count} family events"

# Create tasks
puts "Creating tasks..."
tasks = []

task_templates = [
  'Mua #{item} cho bé', 'Chuẩn bị #{preparation}', 'Đăng ký #{registration}',
  'Nấu #{food}', 'Dọn dẹp #{cleanup}', 'Kiểm tra #{checkup}',
  'Đặt lịch #{appointment}', 'Mua sắm #{shopping}'
]

items = ['tã', 'sữa', 'đồ chơi', 'quần áo', 'sách', 'vitamin']
preparations = ['đồ đi học', 'quần áo mùa đông', 'dụng cụ học tập']
registrations = ['lớp học', 'trường mầm non', 'khóa bơi', 'lớp nhảy']
foods = ['cháo dinh dưỡng', 'sinh tố', 'bánh cho bé', 'súp rau củ']
cleanups = ['phòng của bé', 'đồ chơi', 'tủ quần áo', 'góc học tập']
checkups = ['bài tập về nhà', 'chiều cao cân nặng', 'răng miệng']
appointments = ['khám bác sĩ', 'cắt tóc', 'chụp ảnh', 'họp cô giáo']
shoppings = ['thực phẩm', 'đồ dùng học tập', 'quần áo', 'đồ chơi']

users.each do |user|
  rand(5..12).times do
    item = items.sample
    preparation = preparations.sample
    registration = registrations.sample
    food = foods.sample
    cleanup = cleanups.sample
    checkup = checkups.sample
    appointment = appointments.sample
    shopping = shoppings.sample
    
    title = task_templates.sample
      .gsub('#{item}', item)
      .gsub('#{preparation}', preparation)
      .gsub('#{registration}', registration)
      .gsub('#{food}', food)
      .gsub('#{cleanup}', cleanup)
      .gsub('#{checkup}', checkup)
      .gsub('#{appointment}', appointment)
      .gsub('#{shopping}', shopping)
    
    due_date = rand(14.days).seconds.from_now
    
    task = Task.create!(
      title: title,
      description: "#{title} - Chi tiết quan trọng",
      priority: rand(1..5),
      due_date: due_date,
      completed: [true, false, false, false].sample, # 25% completed
      user: user
    )
    tasks << task
  end
end

puts "✅ Created #{tasks.count} tasks"

# Create marketplace items
puts "Creating marketplace items..."
items = []

marketplace_categories = ['toys', 'clothes', 'books', 'furniture', 'other']
conditions = ['like_new', 'good', 'fair']
item_names = [
  'Xe đẩy em bé', 'Ghế ăn dặm', 'Cũi em bé', 'Bàn học trẻ em',
  'Đồ chơi gỗ', 'Lego Duplo', 'Búp bê', 'Xe ô tô điều khiển',
  'Quần áo carter', 'Áo khoác mùa đông', 'Giày tập đi', 'Mũ bảo hiểm',
  'Sách tranh', 'Truyện song ngữ', 'Sách học toán', 'Bộ flashcard',
  'Tủ đựng đồ chơi', 'Kệ sách', 'Thảm chơi', 'Rèm cửa'
]

users.each do |user|
  rand(2..6).times do
    name = item_names.sample
    category = marketplace_categories.sample
    condition = conditions.sample
    
    base_price = case category
    when 'furniture' then rand(500_000..3_000_000)
    when 'toys' then rand(50_000..800_000)
    when 'clothes' then rand(20_000..300_000)
    when 'books' then rand(10_000..200_000)
    else rand(30_000..500_000)
    end
    
    # Adjust price based on condition
    price = case condition
    when 'like_new' then base_price * 0.8
    when 'good' then base_price * 0.6
    when 'fair' then base_price * 0.4
    end
    
    item = MarketplaceItem.create!(
      title: "#{name} #{condition == 'like_new' ? 'như mới' : condition == 'good' ? 'tình trạng tốt' : 'giá rẻ'}",
      description: "#{name} cho bé, #{condition == 'like_new' ? 'còn rất mới' : condition == 'good' ? 'sử dụng ít' : 'có dấu hiệu sử dụng nhưng vẫn tốt'}. Liên hệ #{user.first_name} để xem hàng.",
      price: price.to_i,
      category: category,
      condition: condition,
      user: user
    )
    items << item
  end
end

puts "✅ Created #{items.count} marketplace items"

# Create some chat messages
puts "Creating chat messages..."
messages = []

chat_contents = [
  'Chào bạn! Mình cần tư vấn về dinh dưỡng cho bé 2 tuổi.',
  'Bé nhà mình hay thức đêm, có cách nào giúp bé ngủ ngon không?',
  'Mình muốn tìm trường mầm non tốt ở quận 1, bạn có gợi ý không?',
  'Cảm ơn bạn đã chia sẻ! Thông tin rất hữu ích.',
  'Bé nhà mình cũng vậy, mình đã thử theo cách bạn nói và thấy hiệu quả.',
  'Bạn có thể chia sẻ thêm về phương pháp này không?'
]

10.times do |i|
  session_id = "chat_session_#{i + 1}"
  
  # Create conversation
  rand(2..6).times do |j|
    role = j % 2 == 0 ? 'user' : 'assistant'
    content = if role == 'user'
      chat_contents.sample
    else
      'Cảm ơn bạn đã chia sẻ! Theo kinh nghiệm của mình thì bạn có thể thử... Chúc bạn thành công!'
    end
    
    message = ChatMessage.create!(
      content: content,
      role: role,
      session_id: session_id,
      user: users.sample
    )
    messages << message
  end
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
puts "   - newuser@example.com / password123"
puts "   - mai.pham@example.com / password123"
puts "   - hung.tran@example.com / password123"
puts "   - linh.vo@example.com / password123"
puts "   - nam.le@example.com / password123"
puts "   - hoa.nguyen@example.com / password123"

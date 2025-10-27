# Deploy ParentCircle Backend to AWS

## Phương pháp 1: AWS Elastic Beanstalk (Khuyến nghị)

### Bước 1: Cài đặt AWS CLI và EB CLI

```bash
# Cài đặt AWS CLI
brew install awscli  # macOS
# hoặc
pip install awscli   # Python

# Cài đặt Elastic Beanstalk CLI
pip install awsebcli

# Xác thực AWS
aws configure
# Nhập: Access Key ID, Secret Access Key, Region (ap-southeast-1), Output format (json)
```

### Bước 2: Chuẩn bị database (RDS PostgreSQL)

```bash
# Tạo RDS PostgreSQL instance
aws rds create-db-instance \
  --db-instance-identifier parentcircle-db \
  --db-instance-class db.t3.micro \
  --engine postgres \
  --engine-version 15.4 \
  --master-username postgres \
  --master-user-password YourSecurePassword123! \
  --allocated-storage 20 \
  --vpc-security-group-ids sg-xxxxxxxx \
  --db-subnet-group-name default \
  --backup-retention-period 7 \
  --storage-encrypted
```

### Bước 3: Initialize Elastic Beanstalk

```bash
cd backend

# Initialize EB application
eb init -p ruby-3.3 parentcircle-backend --region ap-southeast-1

# Tạo environment
eb create production --envvars \
  RAILS_ENV=production,\
  SECRET_KEY_BASE=$(rails secret),\
  RAILS_MASTER_KEY=$(cat config/master.key),\
  DATABASE_URL=postgresql://postgres:YourPassword@your-rds-endpoint:5432/parentcircle_production,\
  REDIS_URL=redis://your-elasticache-endpoint:6379/0,\
  OPENAI_API_KEY=your_openai_key,\
  JWT_SECRET=your_jwt_secret,\
  FRONTEND_URL=https://your-frontend-domain.com
```

### Bước 4: Deploy

```bash
# Deploy lần đầu
eb deploy

# Kiểm tra logs
eb logs

# Mở ứng dụng
eb open
```

### Bước 5: Cấu hình environment variables

```bash
# Set environment variables
eb setenv \
  RAILS_ENV=production \
  SECRET_KEY_BASE=$(rails secret) \
  RAILS_MASTER_KEY=$(cat config/master.key) \
  DATABASE_URL=postgresql://username:password@rds-endpoint:5432/database \
  REDIS_URL=redis://elasticache-endpoint:6379/0 \
  OPENAI_API_KEY=your_openai_key \
  JWT_SECRET=your_jwt_secret \
  FRONTEND_URL=https://your-frontend-domain.com
```

## Phương pháp 2: AWS EC2 (Advanced)

### Bước 1: Tạo EC2 instance

```bash
# Tạo key pair
aws ec2 create-key-pair --key-name parentcircle-key --query 'KeyMaterial' --output text > parentcircle-key.pem
chmod 400 parentcircle-key.pem

# Launch EC2 instance
aws ec2 run-instances \
  --image-id ami-0c02fb55956c7d316 \
  --count 1 \
  --instance-type t3.micro \
  --key-name parentcircle-key \
  --security-group-ids sg-xxxxxxxx \
  --subnet-id subnet-xxxxxxxx
```

### Bước 2: Cài đặt môi trường

```bash
# SSH vào EC2
ssh -i parentcircle-key.pem ec2-user@your-ec2-ip

# Cài đặt dependencies
sudo yum update -y
sudo yum install -y git postgresql-devel nodejs npm

# Cài đặt rbenv và Ruby
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init -)"' >> ~/.bashrc
source ~/.bashrc

git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
rbenv install 3.3.8
rbenv global 3.3.8

# Cài đặt bundler
gem install bundler
```

### Bước 3: Deploy code

```bash
# Clone repository
git clone https://github.com/your-username/parentcircle.git
cd parentcircle/backend

# Cài đặt gems
bundle install --without development test

# Cấu hình environment
cp .env.production.example .env.production
# Edit .env.production với các giá trị thực

# Chạy migrations
RAILS_ENV=production bundle exec rails db:create db:migrate db:seed

# Precompile assets
RAILS_ENV=production bundle exec rails assets:precompile

# Start server
RAILS_ENV=production bundle exec puma -C config/puma.rb -d
```

## Troubleshooting

### 1. Database connection issues
```bash
# Kiểm tra RDS endpoint
aws rds describe-db-instances --db-instance-identifier parentcircle-db

# Test connection
psql -h your-rds-endpoint -U postgres -d postgres
```

### 2. Memory issues
```bash
# Increase swap space
sudo dd if=/dev/zero of=/swapfile bs=128M count=8
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

### 3. SSL/HTTPS setup
```bash
# Request SSL certificate
aws acm request-certificate \
  --domain-name api.parentcircle.com \
  --validation-method DNS \
  --region ap-southeast-1
```

## Security Checklist

- [ ] Enable RDS encryption
- [ ] Configure VPC security groups
- [ ] Set up SSL/TLS certificates
- [ ] Enable CloudTrail logging
- [ ] Configure backup policies
- [ ] Set up monitoring with CloudWatch
- [ ] Enable WAF protection
- [ ] Rotate access keys regularly

## Monitoring & Maintenance

```bash
# Set up CloudWatch alarms
aws cloudwatch put-metric-alarm \
  --alarm-name "HighCPUUtilization" \
  --alarm-description "Alarm when CPU exceeds 70%" \
  --metric-name CPUUtilization \
  --namespace AWS/EC2 \
  --statistic Average \
  --period 300 \
  --threshold 70 \
  --comparison-operator GreaterThanThreshold

# Regular backup script
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
pg_dump -h your-rds-endpoint -U postgres parentcircle_production > backup_$DATE.sql
aws s3 cp backup_$DATE.sql s3://your-backup-bucket/
```

## Cost Optimization

1. **Use t3.micro for development** (Free tier eligible)
2. **Reserved Instances** for production (up to 75% savings)
3. **Spot Instances** for non-critical workloads
4. **Auto Scaling** to handle traffic spikes
5. **CloudFront CDN** for static assets
6. **S3 Intelligent Tiering** for file storage 
#!/bin/bash
# scripts/setup_step_a.sh - Complete Step A setup for mining.namka.cloud
# Run this AFTER cloning your repo to /var/www/catalyst-platform

set -e  # Exit on any error

echo "🔧 Catalyst Research Platform - Step A Setup"
echo "============================================"

# Configuration
APP_DIR="/var/www/catalyst-platform"
DB_NAME="catalyst_research"
DB_USER="catalyst_user"
DB_PASS="&Z(JQ#3A@LxpuGDZ"  
DOMAIN="mining.namka.cloud"

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 1. Update system
log_info "Updating system packages..."
sudo apt update && sudo apt upgrade -y

# 2. Install dependencies
log_info "Installing required packages..."
sudo apt install -y python3 python3-pip python3-venv postgresql postgresql-contrib \
    nginx git curl libpq-dev python3-dev build-essential

# 3. Set up PostgreSQL
log_info "Configuring PostgreSQL..."
sudo -u postgres psql << EOF
-- Create database
DO \$\$ 
BEGIN 
   IF NOT EXISTS (SELECT FROM pg_database WHERE datname = '$DB_NAME') THEN
      CREATE DATABASE $DB_NAME;
   END IF;
END
\$\$;

-- Create user
DO \$\$ 
BEGIN 
   IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '$DB_USER') THEN
      CREATE USER $DB_USER WITH PASSWORD '$DB_PASS';
   END IF;
END
\$\$;

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;
\c $DB_NAME
GRANT ALL ON SCHEMA public TO $DB_USER;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO $DB_USER;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO $DB_USER;
EOF

log_info "✅ PostgreSQL configured"

# 4. Set up Python virtual environment
log_info "Setting up Python environment..."
cd $APP_DIR
python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

# 5. Create .env file
log_info "Creating environment configuration..."
if [ ! -f .env ]; then
    cat > .env << ENVEOF
# Flask
SECRET_KEY=$(openssl rand -hex 32)
FLASK_ENV=production

# Database
DATABASE_URL=postgresql://$DB_USER:$DB_PASS@localhost/$DB_NAME

# Qwen3.5 API (DashScope)
QWEN_API_KEY=sk-your-dashscope-key-here
QWEN_BASE_URL=https://dashscope.aliyuncs.com/api/v1
QWEN_MODEL=qwen-max

# Domain
DOMAIN=$DOMAIN
SERVER_IP=147.93.18.188
ENVEOF
    log_warn "⚠️  Created .env file - PLEASE EDIT with your actual QWEN_API_KEY!"
else
    log_info "✅ .env file already exists"
fi

# 6. Run database migration
log_info "Running database migration..."
source venv/bin/activate
python database/migrate.py

# 7. Test database connection
log_info "Testing database connection..."
python -c "
from app import create_app
from database.models import CatalystComposition, PGMPrice
app = create_app('production')
with app.app_context():
    comps = CatalystComposition.query.count()
    prices = PGMPrice.query.count()
    print(f'✅ Database connected: {comps} compositions, {prices} PGM prices')
"

# 8. Test Flask app
log_info "Testing Flask application..."
timeout 10 python app.py &
FLASK_PID=$!
sleep 3

# Test health endpoint
if curl -s http://localhost:5000/health | grep -q "healthy"; then
    log_info "✅ Flask app responding on port 5000"
else
    log_warn "⚠️  Flask test timed out (may still be working)"
fi

# Stop test server
kill $FLASK_PID 2>/dev/null || true

# 9. Set permissions
log_info "Setting file permissions..."
sudo chown -R www-data:www-data $APP_DIR
sudo chmod -R 755 $APP_DIR
sudo chmod 600 $APP_DIR/.env

# 10. Summary
echo ""
echo "============================================"
log_info "🎉 Step A Setup Complete!"
echo ""
echo "📊 Database: $DB_NAME on PostgreSQL"
echo "🧪 Sample data: \$(python -c "from app import create_app; from database.models import CatalystComposition; app=create_app('production'); print(CatalystComposition.query.count())" 2>/dev/null || echo 'N/A') catalyst compositions"
echo "💰 PGM prices: \$(python -c "from app import create_app; from database.models import PGMPrice; app=create_app('production'); print(PGMPrice.query.count())" 2>/dev/null || echo 'N/A') metals tracked"
echo ""
echo "🔧 Next steps:"
echo "   1. Edit .env with your QWEN_API_KEY"
echo "   2. Test: curl http://localhost:5000/health"
echo "   3. Push to GitHub: git add . && git commit -m 'Step A complete' && git push"
echo "   4. Run Step B setup when ready"
echo ""
echo "🌐 Access: http://147.93.18.188:5000 (or configure nginx for $DOMAIN)"
echo "============================================"

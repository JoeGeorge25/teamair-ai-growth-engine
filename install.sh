#!/bin/bash
#
# TeamAir AI - Local Business Growth Engine
# One-Command Installer
#

set -e

TEAMAIR_VERSION="1.0.0"
INSTALL_DIR="$HOME/teamair-ai"
LOG_FILE="/tmp/teamair-install.log"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging
log() {
    echo -e "${BLUE}[TeamAir AI]${NC} $1" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_FILE"
    exit 1
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1" | tee -a "$LOG_FILE"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1" | tee -a "$LOG_FILE"
}

# Header
clear
cat << "EOF"
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║   ████████╗███████╗ █████╗ ███╗   ███╗ █████╗ ██╗██████╗  ║
║   ╚══██╔══╝██╔════╝██╔══██╗████╗ ████║██╔══██╗██║██╔══██╗ ║
║      ██║   █████╗  ███████║██╔████╔██║███████║██║██████╔╝ ║
║      ██║   ██╔══╝  ██╔══██║██║╚██╔╝██║██╔══██║██║██╔══██╗ ║
║      ██║   ███████╗██║  ██║██║ ╚═╝ ██║██║  ██║██║██║  ██║ ║
║      ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝     ╚═╝╚═╝  ╚═╝╚═╝╚═╝  ╚═╝ ║
║                                                           ║
║         Local Business Growth Engine v1.0.0               ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝

EOF

log "Starting installation..."

# Check prerequisites
log "Checking prerequisites..."

# Check Node.js
if ! command -v node &> /dev/null; then
    log "Installing Node.js..."
    curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
    sudo apt-get install -y nodejs
fi

NODE_VERSION=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
    error "Node.js 18+ required. Found: $(node --version)"
fi
success "Node.js $(node --version) ✓"

# Check Python
if ! command -v python3 &> /dev/null; then
    log "Installing Python..."
    sudo apt-get update && sudo apt-get install -y python3 python3-pip
fi
success "Python $(python3 --version) ✓"

# Check Git
if ! command -v git &> /dev/null; then
    log "Installing Git..."
    sudo apt-get install -y git
fi
success "Git $(git --version | cut -d' ' -f3) ✓"

# Check Vercel CLI
if ! command -v vercel &> /dev/null; then
    log "Installing Vercel CLI..."
    npm install -g vercel
fi
success "Vercel CLI ✓"

# Create installation directory
log "Creating installation directory..."
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

# Clone skills repository
log "Downloading TeamAir AI components..."
if [ -d "$INSTALL_DIR/openclaw-skills" ]; then
    cd openclaw-skills
    git pull
else
    git clone https://github.com/JoeGeorge25/openclaw-skills.git
fi
success "Components downloaded ✓"

# Install dependencies for each skill
log "Installing skill dependencies..."

cd "$INSTALL_DIR/openclaw-skills/telnyx-sms"
npm install
success "Telnyx SMS dependencies ✓"

cd "$INSTALL_DIR/openclaw-skills/conversation-system"
npm install
success "Conversation System dependencies ✓"

# Create configuration template
log "Creating configuration..."

cat > "$INSTALL_DIR/.env.template" << 'ENVFILE'
# TeamAir AI Configuration
# Copy this to .env and fill in your values

# Business Info
BUSINESS_NAME=Your Business Name
BUSINESS_PHONE=+1234567890
BUSINESS_INDUSTRY=service
BUSINESS_LOCATION=Your City, ST

# Telnyx (Get from https://telnyx.com)
TELNYX_API_KEY=your_telnyx_api_key
TELNYX_PHONE_NUMBER=+1234567890

# OpenAI (Get from https://platform.openai.com)
OPENAI_API_KEY=your_openai_key

# Upstash Redis (Get from https://upstash.com)
UPSTASH_REDIS_REST_URL=your_redis_url
UPSTASH_REDIS_REST_TOKEN=your_redis_token

# TeamAir API Key (Generate a secure random string)
TEAMAIR_API_KEY=your_secure_api_key

# Vercel (Optional - for deployment)
VERCEL_TOKEN=your_vercel_token
ENVFILE

success "Configuration template created ✓"

# Create startup script
cat > "$INSTALL_DIR/start.sh" << 'STARTFILE'
#!/bin/bash
cd "$HOME/teamair-ai/openclaw-skills/telnyx-sms"
npm run dev
STARTFILE
chmod +x "$INSTALL_DIR/start.sh"

# Create deployment script
cat > "$INSTALL_DIR/deploy.sh" << 'DEPLOYFILE'
#!/bin/bash
echo "Deploying TeamAir AI..."
cd "$HOME/teamair-ai/openclaw-skills/telnyx-sms"
vercel --prod
echo "✓ Deployment complete!"
DEPLOYFILE
chmod +x "$INSTALL_DIR/deploy.sh"

# Create configuration wizard
cat > "$INSTALL_DIR/configure.sh" << 'CONFIGFILE'
#!/bin/bash
echo "TeamAir AI Configuration Wizard"
echo "================================"
echo ""

read -p "Business Name: " business_name
read -p "Business Phone (+1234567890): " business_phone
read -p "Industry (service/retail/healthcare/legal): " industry
read -p "City, State: " location

echo ""
echo "API Keys (get from dashboard links):"
echo "  Telnyx: https://portal.telnyx.com"
echo "  OpenAI: https://platform.openai.com"
echo "  Upstash: https://console.upstash.com"
echo ""

read -p "Telnyx API Key: " telnyx_key
read -p "Telnyx Phone Number: " telnyx_phone
read -p "OpenAI API Key: " openai_key
read -p "Upstash Redis URL: " redis_url
read -p "Upstash Redis Token: " redis_token

# Generate secure API key
teamair_key=$(openssl rand -hex 32)

# Create .env file
cat > "$HOME/teamair-ai/.env" << EOF
BUSINESS_NAME=$business_name
BUSINESS_PHONE=$business_phone
BUSINESS_INDUSTRY=$industry
BUSINESS_LOCATION=$location
TELNYX_API_KEY=$telnyx_key
TELNYX_PHONE_NUMBER=$telnyx_phone
OPENAI_API_KEY=$openai_key
UPSTASH_REDIS_REST_URL=$redis_url
UPSTASH_REDIS_REST_TOKEN=$redis_token
TEAMAIR_API_KEY=$teamair_key
EOF

echo ""
echo "✓ Configuration saved to ~/.env"
echo ""
echo "Your TeamAir API Key: $teamair_key"
echo "(Save this - you'll need it for API calls)"
CONFIGFILE
chmod +x "$INSTALL_DIR/configure.sh"

# Final output
clear
cat << EOF

╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║           ✓ INSTALLATION COMPLETE                         ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝

📁 Installation Directory: $INSTALL_DIR

🚀 Next Steps:

1. Configure your system:
   cd $INSTALL_DIR
   ./configure.sh

2. Start development server:
   ./start.sh

3. Deploy to production:
   ./deploy.sh

📖 Documentation:
   - Setup Guide: $INSTALL_DIR/openclaw-skills/telnyx-sms/SETUP_GUIDE.md
   - Full Docs: https://docs.teamair.ai

💬 Support:
   - Discord: https://discord.gg/teamair
   - Email: support@teamair.ai

═══════════════════════════════════════════════════════════

EOF

success "TeamAir AI v$TEAMAIR_VERSION installed successfully!"

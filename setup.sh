#!/bin/bash

# Telegram Video Downloader Bot Setup Script
# This script installs dependencies and sets up the bot to run in background

echo "🎬 Setting up Telegram Video Downloader Bot..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if Python 3 is installed
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}❌ Python 3 is not installed. Please install Python 3 first.${NC}"
    exit 1
fi

# Check if pip is installed
if ! command -v pip3 &> /dev/null; then
    echo -e "${YELLOW}⚠️ pip3 not found. Installing pip...${NC}"
    sudo apt update
    sudo apt install -y python3-pip
fi

# Create virtual environment (optional but recommended)
echo -e "${BLUE}📦 Creating virtual environment...${NC}"
python3 -m venv venv
source venv/bin/activate

# Install dependencies
echo -e "${BLUE}📦 Installing Python dependencies...${NC}"
pip install -r requirements.txt

# Check if BOT_TOKEN is set
if [ -z "$BOT_TOKEN" ]; then
    echo -e "${YELLOW}⚠️ BOT_TOKEN environment variable not set.${NC}"
    echo -e "${BLUE}Please set your bot token:${NC}"
    echo "export BOT_TOKEN='your_bot_token_here'"
    echo ""
    echo -e "${BLUE}To get your bot token:${NC}"
    echo "1. Open Telegram and search for @BotFather"
    echo "2. Send /newbot command"
    echo "3. Follow instructions to create your bot"
    echo "4. Copy the token provided by BotFather"
    echo ""
    exit 1
fi

echo -e "${GREEN}✅ Setup completed!${NC}"
echo ""
echo -e "${BLUE}🚀 To start the bot:${NC}"
echo "1. Run: source venv/bin/activate"
echo "2. Run: python3 telegram_video_downloader_bot.py"
echo ""
echo -e "${BLUE}💡 To keep bot running after closing terminal:${NC}"
echo "1. Run: nohup python3 telegram_video_downloader_bot.py &"
echo "2. Or use: screen -S bot python3 telegram_video_downloader_bot.py"
echo "3. Or install as systemd service (see README.md)"
echo ""
echo -e "${GREEN}🎉 Bot setup complete!${NC}"
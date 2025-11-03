#!/bin/bash

# Simple script to run the Telegram video downloader bot

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🎬 Telegram Video Downloader Bot${NC}"
echo "=================================="

# Check if BOT_TOKEN is set
if [ -z "$BOT_TOKEN" ]; then
    echo -e "${RED}❌ BOT_TOKEN environment variable not set!${NC}"
    echo ""
    echo -e "${YELLOW}📝 To set your bot token:${NC}"
    echo "export BOT_TOKEN='your_bot_token_here'"
    echo ""
    echo -e "${YELLOW}🤖 To get your bot token:${NC}"
    echo "1. Open Telegram and search for @BotFather"
    echo "2. Send /newbot command"
    echo "3. Follow instructions to create your bot"
    echo "4. Copy the token provided by BotFather"
    echo ""
    exit 1
fi

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo -e "${YELLOW}⚠️ Virtual environment not found. Running setup first...${NC}"
    chmod +x setup.sh
    ./setup.sh
fi

echo -e "${GREEN}✅ Bot token configured${NC}"
echo ""

# Ask user how they want to run the bot
echo -e "${BLUE}How would you like to run the bot?${NC}"
echo "1. Run in foreground (press Ctrl+C to stop)"
echo "2. Run in background using nohup"
echo "3. Run in screen session"
echo "4. Install as systemd service"
echo "5. Run once and exit"
echo ""
read -p "Choose option (1-5): " choice

case $choice in
    1)
        echo -e "${GREEN}🚀 Starting bot in foreground...${NC}"
        source venv/bin/activate
        python3 telegram_video_downloader_bot.py
        ;;
    2)
        echo -e "${GREEN}🚀 Starting bot in background...${NC}"
        source venv/bin/activate
        nohup python3 telegram_video_downloader_bot.py > bot.log 2>&1 &
        echo "Bot started in background. PID: $!"
        echo "Check logs: tail -f bot.log"
        echo "Stop bot: pkill -f telegram_video_downloader_bot.py"
        ;;
    3)
        echo -e "${GREEN}🚀 Starting bot in screen session...${NC}"
        
        # Check if screen is installed
        if ! command -v screen &> /dev/null; then
            echo -e "${YELLOW}Installing screen...${NC}"
            sudo apt update && sudo apt install -y screen
        fi
        
        source venv/bin/activate
        screen -dmS telegram-bot python3 telegram_video_downloader_bot.py
        echo "Bot started in screen session 'telegram-bot'"
        echo "Attach to session: screen -r telegram-bot"
        echo "Detach from session: Ctrl+A then D"
        ;;
    4)
        echo -e "${GREEN}🚀 Installing as systemd service...${NC}"
        
        # Ask for user
        read -p "Enter your username (current: $USER): " username
        if [ -z "$username" ]; then
            username=$USER
        fi
        
        # Update service file
        sed -i "s/User=ubuntu/User=$username/g" telegram-bot.service
        sed -i "s|WorkingDirectory=/home/ubuntu/video-bot|WorkingDirectory=$(pwd)|g" telegram-bot.service
        sed -i "s|ExecStart=/home/ubuntu/video-bot/venv/bin/python|ExecStart=$(pwd)/venv/bin/python|g" telegram-bot.service
        sed -i "s/Environment=BOT_TOKEN=YOUR_BOT_TOKEN_HERE/Environment=BOT_TOKEN=$BOT_TOKEN/g" telegram-bot.service
        
        # Install service
        sudo cp telegram-bot.service /etc/systemd/system/
        sudo systemctl daemon-reload
        sudo systemctl enable telegram-bot
        sudo systemctl start telegram-bot
        
        echo "Service installed and started!"
        echo "Check status: sudo systemctl status telegram-bot"
        echo "View logs: sudo journalctl -u telegram-bot -f"
        ;;
    5)
        echo -e "${GREEN}🚀 Running bot once...${NC}"
        source venv/bin/activate
        python3 telegram_video_downloader_bot.py
        ;;
    *)
        echo -e "${RED}Invalid option${NC}"
        exit 1
        ;;
esac
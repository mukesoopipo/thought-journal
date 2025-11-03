#!/bin/bash

# Bot monitoring script
# Shows status, logs, and allows restarting the bot

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

show_status() {
    echo -e "${BLUE}🤖 Telegram Bot Status${NC}"
    echo "==================="
    
    # Check if bot process is running
    if pgrep -f telegram_video_downloader_bot.py > /dev/null; then
        echo -e "Status: ${GREEN}✅ Running${NC}"
        
        # Get process info
        pid=$(pgrep -f telegram_video_downloader_bot.py)
        echo "PID: $pid"
        
        # Get memory usage
        mem=$(ps -p $pid -o rss= | awk '{print $1/1024}')
        echo "Memory: ${mem}MB"
        
        # Get CPU usage
        cpu=$(ps -p $pid -o %cpu= | awk '{print $1}')
        echo "CPU: ${cpu}%"
        
        # Check if listening on port (if using webhook)
        if netstat -tulpn 2>/dev/null | grep -q ":8080"; then
            echo "Port 8080: ${GREEN}Open${NC}"
        else
            echo "Port 8080: ${YELLOW}Not used (polling mode)${NC}"
        fi
    else
        echo -e "Status: ${RED}❌ Not running${NC}"
    fi
    
    echo ""
}

show_logs() {
    echo -e "${BLUE}📜 Recent Logs${NC}"
    echo "=============="
    
    # Check different log sources
    if systemctl is-active --quiet telegram-bot 2>/dev/null; then
        echo -e "${YELLOW}Systemd service logs:${NC}"
        sudo journalctl -u telegram-bot -n 20 --no-pager
    elif [ -f "bot.log" ]; then
        echo -e "${YELLOW}Bot log file:${NC}"
        tail -20 bot.log
    else
        echo -e "${RED}No logs found${NC}"
    fi
    
    echo ""
}

show_menu() {
    echo -e "${PURPLE}📋 Menu${NC}"
    echo "========="
    echo "1. Show status"
    echo "2. Show recent logs"
    echo "3. Restart bot"
    echo "4. Start bot"
    echo "5. Stop bot"
    echo "6. Check disk space"
    echo "7. Check memory usage"
    echo "8. Exit"
    echo ""
}

restart_bot() {
    echo -e "${YELLOW}🔄 Restarting bot...${NC}"
    
    # Try different methods
    if systemctl is-active --quiet telegram-bot 2>/dev/null; then
        sudo systemctl restart telegram-bot
        echo "Systemd service restarted"
    elif pgrep -f telegram_video_downloader_bot.py > /dev/null; then
        pkill -f telegram_video_downloader_bot.py
        sleep 2
        source venv/bin/activate
        nohup python3 telegram_video_downloader_bot.py > bot.log 2>&1 &
        echo "Process restarted"
    else
        echo "Bot is not running. Use option 4 to start it."
    fi
    
    sleep 3
    show_status
}

start_bot() {
    echo -e "${GREEN}🚀 Starting bot...${NC}"
    
    if systemctl is-active --quiet telegram-bot 2>/dev/null; then
        echo "Bot is already running via systemd"
    elif pgrep -f telegram_video_downloader_bot.py > /dev/null; then
        echo "Bot is already running as a process"
    else
        source venv/bin/activate
        nohup python3 telegram_video_downloader_bot.py > bot.log 2>&1 &
        echo "Bot started in background"
    fi
    
    sleep 3
    show_status
}

stop_bot() {
    echo -e "${RED}🛑 Stopping bot...${NC}"
    
    if systemctl is-active --quiet telegram-bot 2>/dev/null; then
        sudo systemctl stop telegram-bot
        echo "Systemd service stopped"
    fi
    
    if pgrep -f telegram_video_downloader_bot.py > /dev/null; then
        pkill -f telegram_video_downloader_bot.py
        echo "Process stopped"
    fi
    
    sleep 2
    show_status
}

check_disk_space() {
    echo -e "${BLUE}💾 Disk Space${NC}"
    echo "=============="
    df -h /tmp
    echo ""
    
    # Check bot log size
    if [ -f "bot.log" ]; then
        log_size=$(du -h bot.log | cut -f1)
        echo "Bot log size: $log_size"
    fi
}

check_memory() {
    echo -e "${BLUE}🧠 Memory Usage${NC}"
    echo "================"
    free -h
    echo ""
    
    if pgrep -f telegram_video_downloader_bot.py > /dev/null; then
        pid=$(pgrep -f telegram_video_downloader_bot.py)
        echo "Bot process details:"
        ps -p $pid -o pid,ppid,user,%cpu,%mem,rss,vsz,comm
    fi
}

# Main loop
clear
show_status

while true; do
    show_menu
    read -p "Choose option (1-8): " choice
    
    case $choice in
        1) clear; show_status; ;;
        2) clear; show_logs; ;;
        3) restart_bot; ;;
        4) start_bot; ;;
        5) stop_bot; ;;
        6) clear; check_disk_space; ;;
        7) clear; check_memory; ;;
        8) echo -e "${GREEN}👋 Goodbye!${NC}"; exit 0; ;;
        *) echo -e "${RED}Invalid option${NC}"; ;;
    esac
    
    echo ""
    read -p "Press Enter to continue..."
    clear
    show_status
done
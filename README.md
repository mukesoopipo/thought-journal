# 🎬 Telegram Video Downloader Bot

A simple and powerful Telegram bot that downloads videos from URLs and sends them directly to users. Perfect for downloading videos on the go!

## ✨ Features

- 📥 **Direct Video Downloads**: Download videos from any URL
- 🎥 **Multiple Formats**: Supports MP4, AVI, MOV, MKV, WebM, FLV, WMV, M4V
- 📊 **File Size Display**: Shows file size before sending
- 🧹 **Auto Cleanup**: Temporary files are automatically deleted
- 🚀 **Background Running**: Can run continuously in background
- 📱 **User Friendly**: Simple commands and clear instructions

## 🚀 Quick Setup

### Prerequisites
- Python 3.7 or higher
- pip3 package manager
- Telegram Bot Token (from @BotFather)

### 1. Create Your Bot

1. Open Telegram and search for `@BotFather`
2. Send `/newbot` command
3. Follow the instructions to create your bot
4. Copy the token provided (it looks like: `1234567890:ABCdefGHIjklMNOpqrsTUVwxyz`)

### 2. Download & Setup

```bash
# Download the bot files
git clone <this-repo> video-bot
cd video-bot

# Run the setup script
chmod +x setup.sh
./setup.sh

# Set your bot token
export BOT_TOKEN="your_bot_token_here"

# Start the bot
source venv/bin/activate
python3 telegram_video_downloader_bot.py
```

### 3. Keep Bot Running

Choose one of these methods to keep your bot running 24/7:

#### Option 1: Using `screen` (Recommended)
```bash
# Install screen
sudo apt install screen

# Start bot in a screen session
screen -S telegram-bot
python3 telegram_video_downloader_bot.py

# Detach screen: Press Ctrl+A then D
# Reattach: screen -r telegram-bot
```

#### Option 2: Using `nohup`
```bash
# Run bot in background
nohup python3 telegram_video_downloader_bot.py > bot.log 2>&1 &

# Check if running
ps aux | grep telegram_video_downloader_bot.py

# View logs
tail -f bot.log

# Stop bot
pkill -f telegram_video_downloader_bot.py
```

#### Option 3: Using systemd (Linux Service) ⭐ Best for Production

Create a systemd service file:

```bash
# Create service file
sudo nano /etc/systemd/system/telegram-bot.service
```

Add this content:
```ini
[Unit]
Description=Telegram Video Downloader Bot
After=network.target

[Service]
Type=simple
User=your_username
WorkingDirectory=/path/to/video-bot
ExecStart=/path/to/video-bot/venv/bin/python telegram_video_downloader_bot.py
Restart=always
RestartSec=10
Environment=BOT_TOKEN=your_bot_token_here

[Install]
WantedBy=multi-user.target
```

Enable and start service:
```bash
# Reload systemd
sudo systemctl daemon-reload

# Enable service
sudo systemctl enable telegram-bot

# Start service
sudo systemctl start telegram-bot

# Check status
sudo systemctl status telegram-bot

# View logs
sudo journalctl -u telegram-bot -f
```

## 📖 Usage

Once your bot is running, users can:

1. **Start the bot**: Send `/start` to get welcome message
2. **Download videos**: Send a URL ending with video extension
3. **Get help**: Send `/help` for usage instructions

### Supported URL Examples:
- `https://example.com/video.mp4`
- `https://site.com/movie.avi`
- `https://url.com/file.mov`
- `https://domain.com/video.webm`

## 🔧 Configuration

### Environment Variables

| Variable | Description | Required |
|----------|-------------|----------|
| `BOT_TOKEN` | Your Telegram bot token | Yes |
| `MAX_FILE_SIZE` | Max file size in bytes (default: 50MB) | No |

### Set Environment Variables

```bash
# Temporary (current session only)
export BOT_TOKEN="your_bot_token_here"

# Permanent (add to ~/.bashrc)
echo 'export BOT_TOKEN="your_bot_token_here"' >> ~/.bashrc
source ~/.bashrc

# For systemd service, add to service file Environment line
```

## 🛠️ Advanced Features

### Custom File Size Limit
```bash
# Set custom limit (100MB = 104857600 bytes)
export MAX_FILE_SIZE=104857600
python3 telegram_video_downloader_bot.py
```

### Custom Temp Directory
```bash
# Custom temporary directory
export TEMP_DIR="/custom/temp/path"
python3 telegram_video_downloader_bot.py
```

## 📊 Monitoring & Logs

### View Bot Logs
```bash
# Screen session logs
screen -r telegram-bot

# nohup logs
tail -f bot.log

# Systemd service logs
sudo journalctl -u telegram-bot -f

# Python logs (if running directly)
python3 telegram_video_downloader_bot.py
```

### Check Bot Status
```bash
# Check if process is running
ps aux | grep telegram_video_downloader_bot.py

# Check port usage (if using webhook)
netstat -tulpn | grep :8080

# Check memory usage
top -p $(pgrep -f telegram_video_downloader_bot.py)
```

## 🔧 Troubleshooting

### Common Issues

**Bot not responding:**
```bash
# Check if bot is running
ps aux | grep telegram_video_downloader_bot.py

# Check logs for errors
tail -f bot.log
```

**Permission denied errors:**
```bash
# Fix file permissions
chmod +x telegram_video_downloader_bot.py
chmod +x setup.sh
```

**Module not found:**
```bash
# Reinstall dependencies
pip install -r requirements.txt

# Or recreate virtual environment
rm -rf venv
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

**Bot token invalid:**
1. Check token format (should be `numbers:letters`)
2. Regenerate token from @BotFather
3. Update environment variable

### Network Issues

Some websites block automated downloads. If you get access denied:

1. Check if URL is accessible in browser
2. Try different video URL
3. Some streaming sites require authentication (not supported)

## 🚀 Deployment Options

### Local Server (VPS)
- Use systemd service for production
- Monitor with PM2 process manager
- Set up SSL certificate for webhook support

### Cloud Hosting (Free)
- **Google Cloud Functions**: Deploy function code
- **Heroku**: Use web dynos
- **Railway**: Simple deployment
- **PythonAnywhere**: Python hosting

### Cloud Run (Google Cloud)
```bash
# Create Dockerfile
cat > Dockerfile << EOF
FROM python:3.11-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
CMD ["python", "telegram_video_downloader_bot.py"]
EOF

# Deploy to Cloud Run
gcloud run deploy telegram-bot \
  --source . \
  --region=us-central1 \
  --allow-unauthenticated \
  --set-env-vars="BOT_TOKEN=$BOT_TOKEN"
```

## 📝 File Structure

```
video-bot/
├── telegram_video_downloader_bot.py  # Main bot code
├── requirements.txt                  # Python dependencies
├── setup.sh                         # Setup script
├── README.md                        # This file
└── venv/                            # Virtual environment (after setup)
```

## 🤝 Contributing

Feel free to fork and improve this bot! Some ideas:

- Add support for YouTube, TikTok downloaders
- Implement user-specific download limits
- Add file format conversion
- Create web interface for management
- Add download progress notifications

## ⚠️ Legal Disclaimer

This bot is for educational purposes. Users are responsible for:

- Complying with copyright laws
- Respecting terms of service of video sources
- Not downloading copyrighted content without permission

## 📄 License

MIT License - feel free to use and modify as needed.

---

**Happy Video Downloading! 🎬🚀**
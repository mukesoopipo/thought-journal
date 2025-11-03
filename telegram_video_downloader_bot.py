#!/usr/bin/env python3
"""
Telegram Video Downloader Bot
A simple bot that downloads videos from URLs and sends them to users.
"""

import os
import logging
import subprocess
import tempfile
import requests
from urllib.parse import urlparse, urljoin
from telegram import Update
from telegram.ext import Application, CommandHandler, MessageHandler, filters, ContextTypes
from telegram.constants import ParseMode
import asyncio
import mimetypes

# Enable logging
logging.basicConfig(
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    level=logging.INFO
)
logger = logging.getLogger(__name__)

# Configuration
BOT_TOKEN = os.getenv('BOT_TOKEN')
MAX_FILE_SIZE = 50 * 1024 * 1024  # 50MB limit for Telegram

class VideoDownloader:
    def __init__(self):
        self.temp_dir = tempfile.mkdtemp()
        logger.info(f"Created temp directory: {self.temp_dir}")
    
    def is_video_url(self, url):
        """Check if URL points to a video file"""
        video_extensions = ['.mp4', '.avi', '.mov', '.mkv', '.webm', '.flv', '.wmv', '.m4v']
        parsed = urlparse(url)
        path = parsed.path.lower()
        return any(path.endswith(ext) for ext in video_extensions)
    
    def extract_filename(self, url):
        """Extract filename from URL"""
        parsed = urlparse(url)
        filename = os.path.basename(parsed.path)
        if not filename or '.' not in filename:
            filename = "video.mp4"
        return filename
    
    def download_video(self, url, filename):
        """Download video from URL"""
        try:
            logger.info(f"Downloading video from: {url}")
            
            # Create headers to mimic a browser
            headers = {
                'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
            }
            
            # Download with progress
            response = requests.get(url, headers=headers, stream=True, timeout=30)
            response.raise_for_status()
            
            total_size = int(response.headers.get('content-length', 0))
            file_path = os.path.join(self.temp_dir, filename)
            
            with open(file_path, 'wb') as file:
                downloaded = 0
                for chunk in response.iter_content(chunk_size=8192):
                    if chunk:
                        file.write(chunk)
                        downloaded += len(chunk)
                        
                        # Log progress for large files
                        if total_size > 10 * 1024 * 1024:  # 10MB
                            progress = (downloaded / total_size) * 100
                            if progress % 10 == 0:  # Log every 10%
                                logger.info(f"Download progress: {progress:.1f}%")
            
            logger.info(f"Download completed: {file_path}")
            return file_path
            
        except Exception as e:
            logger.error(f"Download failed: {e}")
            raise Exception(f"Failed to download video: {str(e)}")
    
    def cleanup(self):
        """Clean up temporary files"""
        try:
            import shutil
            shutil.rmtree(self.temp_dir)
            logger.info("Cleaned up temp directory")
        except Exception as e:
            logger.error(f"Cleanup failed: {e}")

async def start_command(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """Handle /start command"""
    welcome_text = """
🎬 **Video Downloader Bot**

I can download videos from URLs and send them to you!

**Supported formats:** MP4, AVI, MOV, MKV, WebM, FLV, WMV, M4V

**How to use:**
1. Send me a video URL (must end with video extension)
2. I'll download it and send it back to you
3. Downloaded files are automatically deleted after sending

**Example URLs:**
• `https://example.com/video.mp4`
• `https://site.com/file.mov`
• `https://url.com/video.webm`

⚠️ **Note:** Maximum file size is 50MB due to Telegram limits.
    """
    
    await update.message.reply_text(welcome_text, parse_mode=ParseMode.MARKDOWN)

async def help_command(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """Handle /help command"""
    help_text = """
🆘 **Help**

**Commands:**
• `/start` - Start the bot
• `/help` - Show this help message

**Usage:**
Simply send me a URL containing a video file. The bot will:
1. Download the video
2. Send it back to you
3. Delete the temporary file

**Requirements:**
• URL must point directly to a video file
• File size must be under 50MB
• Supported formats: MP4, AVI, MOV, MKV, WebM, FLV, WMV, M4V

**Troubleshooting:**
• Make sure the URL is direct (ends with video extension)
• Check that the file is accessible
• Some sites may block automated downloads
    """
    
    await update.message.reply_text(help_text, parse_mode=ParseMode.MARKDOWN)

async def download_video(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """Handle video download requests"""
    url = update.message.text.strip()
    user = update.message.from_user
    user_id = user.id
    
    # Validate URL
    if not url.startswith(('http://', 'https://')):
        await update.message.reply_text(
            "❌ Invalid URL. Please provide a valid HTTP/HTTPS URL."
        )
        return
    
    # Check if it's a video URL
    downloader = VideoDownloader()
    if not downloader.is_video_url(url):
        await update.message.reply_text(
            "❌ This doesn't appear to be a video URL.\n\n"
            "Please provide a URL that ends with a video extension like:\n"
            ".mp4, .avi, .mov, .mkv, .webm, .flv, .wmv, .m4v"
        )
        return
    
    # Send initial message
    processing_msg = await update.message.reply_text(
        "🔄 Starting download..."
    )
    
    try:
        # Extract filename
        filename = downloader.extract_filename(url)
        if not filename.lower().endswith(('.mp4', '.avi', '.mov', '.mkv', '.webm', '.flv', '.wmv', '.m4v')):
            filename += ".mp4"
        
        await processing_msg.edit_text(
            f"📥 Downloading {filename}..."
        )
        
        # Download video
        file_path = downloader.download_video(url, filename)
        
        # Check file size
        file_size = os.path.getsize(file_path)
        if file_size > MAX_FILE_SIZE:
            await processing_msg.edit_text(
                f"❌ File too large! ({file_size / 1024 / 1024:.1f}MB)\n"
                f"Maximum allowed size is {MAX_FILE_SIZE / 1024 / 1024:.1f}MB"
            )
            return
        
        await processing_msg.edit_text(
            f"📤 Sending {filename} ({file_size / 1024 / 1024:.1f}MB)..."
        )
        
        # Send video
        with open(file_path, 'rb') as video_file:
            await update.message.reply_video(
                video=video_file,
                caption=f"✅ {filename}\n📊 Size: {file_size / 1024 / 1024:.1f}MB\n👤 From: {user.first_name}"
            )
        
        await processing_msg.edit_text("✅ Download and send completed!")
        
    except requests.exceptions.RequestException as e:
        await processing_msg.edit_text(
            f"❌ Download failed: Network error\n"
            f"Please check the URL and try again."
        )
        logger.error(f"Network error: {e}")
        
    except Exception as e:
        await processing_msg.edit_text(
            f"❌ Download failed: {str(e)}\n"
            f"Please check the URL and try again."
        )
        logger.error(f"Download error: {e}")
        
    finally:
        # Cleanup
        try:
            if 'file_path' in locals() and os.path.exists(file_path):
                os.remove(file_path)
                logger.info(f"Deleted temporary file: {file_path}")
        except Exception as e:
            logger.error(f"Cleanup error: {e}")
        
        downloader.cleanup()

async def error_handler(update: Update, context: ContextTypes.DEFAULT_TYPE):
    """Handle errors"""
    logger.warning(f'Update "{update}" caused error "{context.error}"')
    if update and update.message:
        await update.message.reply_text(
            "❌ An error occurred. Please try again later."
        )

def main():
    """Run the bot"""
    if not BOT_TOKEN:
        logger.error("BOT_TOKEN environment variable is not set!")
        print("❌ Please set your BOT_TOKEN environment variable")
        print("Example: export BOT_TOKEN='your_bot_token_here'")
        return
    
    # Create application
    application = Application.builder().token(BOT_TOKEN).build()
    
    # Add handlers
    application.add_handler(CommandHandler("start", start_command))
    application.add_handler(CommandHandler("help", help_command))
    application.add_handler(MessageHandler(filters.TEXT & ~filters.COMMAND, download_video))
    
    # Add error handler
    application.add_error_handler(error_handler)
    
    # Start the bot
    logger.info("🚀 Starting Telegram Video Downloader Bot...")
    print("🤖 Bot is running! Press Ctrl+C to stop.")
    
    try:
        application.run_polling(allowed_updates=Update.ALL_TYPES)
    except KeyboardInterrupt:
        logger.info("Bot stopped by user")
    except Exception as e:
        logger.error(f"Bot error: {e}")

if __name__ == '__main__':
    main()
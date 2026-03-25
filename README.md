# 🚀 AWS Bash Backup Automation

## 📌 Overview
This project automates:
- Backup of application files
- Upload to AWS S3
- Cleanup of old backups
- Logging system

---

## ⚙️ Tech Stack
- Bash
- AWS CLI
- Linux
- Cron

---

## 📂 Features
- Automated tar backup
- S3 upload
- Retention policy (local + S3)
- Error handling
- Logging

---

## 🔧 Setup

### 1. Install AWS CLI
sudo apt install awscli
aws configure


### 2. Update config.env
S3_BUCKET="your-bucket"
SOURCE_DIR="/your/path"


### 3. Make script executable
chmod +x backup.sh


### 4. Run manually
./backup.sh


### 5. Setup cron
crontab -e


---

## 📊 Use Cases
- Web server backup
- Disaster recovery
- DevOps automation

---

## 💡 Future Improvements
- SNS notifications
- Multi-server backup
- Encryption support
# GuanYu System Documentation

Welcome to the GuanYu System Documentation! This guide will help you understand, maintain, and operate the GuanYu worker management system. Whether you're setting up backups, managing permissions, or troubleshooting issues, we've got you covered.

## Quick Navigation
- [System Overview](#system-architecture-overview) - How everything connects
- [Backup & Recovery](#1-backup-disaster--recovery-plan) - Keep your data safe
- [Updates & Notifications](#2-updates--system-notifications) - Stay informed
- [API Integration](#3-api-integration-guidelines) - Connect with other systems
- [Deployment](#4-deployment-architecture) - Multi-tenant setup
- [Security & Access](#5-system-access-and-firewall-requirements-local-network-only) - Network configuration
- [User Permissions](#6-permissions-matrix) - Who can do what
- [Data Management](#8-data-freshness--refresh-intervals) - How data flows
- [Security Protocols](#9-encryption-protocols--standards) - Keeping data secure

## System Architecture Overview

Let's start with the big picture. GuanYu runs on your local network, keeping all your sensitive data within your organization. Here's how everything connects:

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000', 'primaryBorderColor':'#000', 'lineColor':'#000', 'secondaryColor':'#f5f5f5', 'tertiaryColor':'#fff', 'background':'#fff', 'mainBkg':'#fff', 'secondBkg':'#f5f5f5', 'tertiaryBkg':'#fff', 'primaryBorderColor':'#000', 'secondaryBorderColor':'#000', 'tertiaryBorderColor':'#000', 'fontFamily':'Arial', 'fontSize':'14px'}}}%%
graph TB
    subgraph "Your Local Network"
        subgraph "User Computers"
            C1[Computer 1]
            C2[Computer 2]
            C3[Computer N]
        end
        
        subgraph "Main Server"
            NGINX[Web Server<br/>Port 80]
            DJANGO[GuanYu Application<br/>Port 8000]
            REDIS[Cache Storage<br/>Port 6379]
            POSTGRES[(Database<br/>Port 5432)]
            MEDIA[Document Storage<br/>/media/]
            STATIC[App Resources<br/>/static/]
        end
        
        subgraph "Backup Systems"
            NAS[Network Storage]
            USB[USB Drives]
            SERVER2[Backup Server]
        end
    end
    
    C1 --> NGINX
    C2 --> NGINX
    C3 --> NGINX
    NGINX --> DJANGO
    DJANGO --> POSTGRES
    DJANGO --> REDIS
    DJANGO --> MEDIA
    NGINX --> STATIC
    POSTGRES -.->|Auto-backup| NAS
    MEDIA -.->|Auto-backup| NAS
    POSTGRES -.->|Manual backup| USB
    MEDIA -.->|Sync| SERVER2
    
    classDef default fill:#fff,stroke:#000,stroke-width:2px,color:#000
    classDef serverNode fill:#f5f5f5,stroke:#000,stroke-width:2px,color:#000
    classDef storageNode fill:#e0e0e0,stroke:#000,stroke-width:2px,color:#000
    
    class NGINX,DJANGO,REDIS serverNode
    class POSTGRES,MEDIA,STATIC,NAS,USB,SERVER2 storageNode
```

## 1. Backup, Disaster & Recovery Plan

### Why Backups Matter
Think of backups as your safety net. Hardware fails, accidents happen, and sometimes people delete things they shouldn't. With a solid backup strategy, you can sleep soundly knowing your data is safe.

### Our Backup Philosophy
We follow the **3-2-1 Rule**: Keep **3** copies of important data, on **2** different storage devices, with **1** copy stored separately from your main server. Simple but effective!

### What Gets Backed Up?
- **Database**: All your worker records, documents, and system data (daily at 2 AM)
- **Uploaded Files**: Photos, documents, and attachments (daily at 3 AM)
- **System Configuration**: Settings and environment files (weekly)
- **Application Code**: The GuanYu software itself (tracked in Git)

### Recovery Targets
- **Recovery Time**: We aim to have you back up and running within 4 hours
- **Data Loss**: Maximum of 24 hours (you'll only lose today's work in worst case)
- **Backup History**: We keep 30 days of daily backups, plus monthly archives for a year

### Setting Up Automated Backups

Let's make your life easier with automated backups. Here's a step-by-step guide:

#### Step 1: Install Required Tools
First, let's make sure your Ubuntu server has everything it needs:

```bash
# Update your system and install backup tools
sudo apt-get update
sudo apt-get install postgresql-client-13 rsync tar gzip cron
```

#### Step 2: Create Your Backup Script
Save this as `/opt/guanyu/scripts/backup_database.sh`:

```bash
#!/bin/bash
# GuanYu Daily Database Backup
# This script runs automatically every night to keep your data safe

# Configuration (adjust these for your setup)
DB_NAME="lyp"
DB_USER="postgres"
BACKUP_DIR="/backup/postgresql"
DAYS_TO_KEEP=30
LOG_FILE="/var/log/guanyu_backup.log"

# Create today's backup
echo "$(date): Starting database backup..." >> $LOG_FILE
BACKUP_FILE="$BACKUP_DIR/${DB_NAME}_$(date +%Y%m%d_%H%M%S).dump"

# Perform the backup
sudo -u postgres pg_dump -d $DB_NAME -Fc -f $BACKUP_FILE

# Check if it worked
if [ $? -eq 0 ]; then
    echo "$(date): [SUCCESS] Database backed up successfully to $BACKUP_FILE" >> $LOG_FILE
    
    # Clean up old backups (keeping last 30 days)
    find $BACKUP_DIR -name "*.dump" -mtime +$DAYS_TO_KEEP -delete
    echo "$(date): Cleaned up backups older than $DAYS_TO_KEEP days" >> $LOG_FILE
else
    echo "$(date): [ERROR] Database backup failed! Please check immediately." >> $LOG_FILE
    # Send alert email here if configured
    exit 1
fi
```

#### Step 3: Schedule Automatic Backups
Now let's tell the system to run this every night:

```bash
# Make the script executable
chmod +x /opt/guanyu/scripts/backup_database.sh

# Open the scheduler
sudo crontab -e

# Add this line to run backups at 2 AM every day:
0 2 * * * /opt/guanyu/scripts/backup_database.sh
```

### How to Restore from Backup

When you need to restore (and we hope you never do!), here's the process:

#### Quick Restore (Some Downtime)
```bash
# 1. Stop the application
sudo systemctl stop gunicorn

# 2. Restore the database
sudo -u postgres dropdb lyp
sudo -u postgres createdb lyp
sudo -u postgres pg_restore -d lyp /backup/postgresql/lyp_20240101_020000.dump

# 3. Start everything back up
sudo systemctl start gunicorn

# You're back in business!
```

#### Smart Restore (Minimal Downtime)
For busy environments where every minute counts:

```bash
# 1. Create a new database alongside the current one
sudo -u postgres createdb lyp_new
sudo -u postgres pg_restore -d lyp_new /backup/postgresql/lyp_backup.dump

# 2. Quick switch (just a few seconds of downtime)
sudo systemctl stop gunicorn
sudo -u postgres psql -c "ALTER DATABASE lyp RENAME TO lyp_old;"
sudo -u postgres psql -c "ALTER DATABASE lyp_new RENAME TO lyp;"
sudo systemctl start gunicorn

# 3. After confirming everything works, remove the old database
sudo -u postgres dropdb lyp_old
```

### Disaster Recovery - Full System Restore

If the worst happens and you need to rebuild from scratch, don't panic. Here's your step-by-step recovery guide:

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000', 'primaryBorderColor':'#000', 'lineColor':'#000', 'secondaryColor':'#f5f5f5', 'background':'#fff', 'mainBkg':'#fff', 'secondBkg':'#f5f5f5'}}}%%
graph TD
    START[Server Failure] --> ASSESS[Assess the Damage]
    ASSESS --> PREP[Prepare New Server]
    
    PREP --> OS[Install Ubuntu]
    OS --> DEPS[Install Software<br/>Python, PostgreSQL, Nginx]
    
    DEPS --> RESTORE_CODE[Restore Application]
    RESTORE_CODE --> RESTORE_DB[Restore Database]
    RESTORE_DB --> RESTORE_MEDIA[Restore Files]
    RESTORE_MEDIA --> RESTORE_CONFIG[Restore Settings]
    
    RESTORE_CONFIG --> MIGRATE[Update Database Schema]
    MIGRATE --> STATIC[Prepare Web Assets]
    STATIC --> SERVICES[Start Services]
    
    SERVICES --> TEST[Test Everything]
    TEST --> VERIFY{Working?}
    VERIFY -->|Yes| COMPLETE[Back Online!]
    VERIFY -->|No| FIX[Troubleshoot]
    FIX --> TEST
    
    classDef default fill:#fff,stroke:#000,stroke-width:2px,color:#000
    classDef criticalNode fill:#000,stroke:#000,stroke-width:2px,color:#fff
    classDef processNode fill:#f5f5f5,stroke:#000,stroke-width:2px,color:#000
    classDef decisionNode fill:#e0e0e0,stroke:#000,stroke-width:2px,color:#000
    
    class START,COMPLETE criticalNode
    class OS,DEPS,RESTORE_CODE,RESTORE_DB,RESTORE_MEDIA,RESTORE_CONFIG processNode
    class VERIFY decisionNode
```

### Backup Best Practices

**Do's:**
- ► Test your backups monthly (restore to a test server)
- ► Keep backup logs and review them weekly
- ► Store at least one backup copy on a different device
- ► Document your restore process and keep it accessible
- ► Always backup before major updates

**Don'ts:**
- ✗ Don't store all backups in the same location as your server
- ✗ Don't assume backups are working without testing
- ✗ Don't ignore backup failure alerts
- ✗ Don't delete old backups without verifying new ones

## 2. Updates & System Notifications

### How We Keep You Informed

GuanYu keeps you in the loop through several channels:

- **Dashboard Alerts**: Important messages right on your home screen
- **In-App Notifications**: Real-time updates that appear as you work
- **Email Notifications**: Critical alerts sent to administrators
- **System Status Bar**: Always-visible indicators for system health

### Notification Priority Levels

We use four priority levels so you know what needs immediate attention:

1. **[CRITICAL]**: System issues requiring immediate action
2. **[HIGH]**: Important updates that need attention soon
3. **[MEDIUM]**: Regular updates and reminders
4. **[LOW]**: Informational messages and tips

### Update Schedule

- **Real-time Notifications**: Refresh every 30 seconds
- **Dashboard Metrics**: Update every 5 minutes
- **System Health Checks**: Run every hour

## 3. API Integration Guidelines

### Connecting GuanYu to Other Systems

Need to integrate GuanYu with other software? We've made it easy with our REST API.

### Getting Started with the API

1. **Authentication**: Get your API token from your user profile
2. **Base URL**: `http://your-server/api/`
3. **Format**: All requests and responses use JSON

### Available Endpoints

Here's what you can do with our API:

- **Workers**: `/api/zone/workers/` - Manage worker records
- **Documents**: `/api/documents/` - Handle document submissions
- **HR Data**: `/api/hr/employees/` - Employee information
- **Audit Logs**: `/api/audit/` - Track system activities

### Rate Limits

To keep things running smoothly for everyone:
- **Regular Users**: 100 requests per hour
- **Administrators**: 1,000 requests per hour

### Example API Request

Here's a simple example to get you started:

```python
import requests

# Your API setup
api_token = "your-token-here"
headers = {"Authorization": f"Token {api_token}"}

# Get list of workers
response = requests.get(
    "http://your-server/api/zone/workers/",
    headers=headers
)

workers = response.json()
print(f"Found {len(workers)} workers")
```

## 4. Deployment Architecture

### Multi-Tenant Setup

GuanYu supports multiple companies (tenants) on a single installation. Each company gets their own isolated data space while sharing the same application. Think of it like apartments in a building - shared structure, private spaces.

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000', 'primaryBorderColor':'#000', 'lineColor':'#000', 'secondaryColor':'#f5f5f5', 'background':'#fff', 'mainBkg':'#fff', 'secondBkg':'#f5f5f5'}}}%%
graph TB
    subgraph "Shared Database Server"
        PUBLIC[Shared Data<br/>- User Accounts<br/>- System Settings]
        
        TENANT1[Company: ABC Corp<br/>- Their Workers<br/>- Their Documents]
        
        TENANT2[Company: XYZ Ltd<br/>- Their Workers<br/>- Their Documents]
        
        TENANTN[Company: Others<br/>- Isolated Data]
    end
    
    subgraph "Users Access Their Company"
        ABC_USER[ABC Corp Staff<br/>abc.guanyu.local]
        XYZ_USER[XYZ Ltd Staff<br/>xyz.guanyu.local]
    end
    
    ABC_USER -->|Automatic Routing| TENANT1
    XYZ_USER -->|Automatic Routing| TENANT2
    
    classDef default fill:#fff,stroke:#000,stroke-width:2px,color:#000
    classDef sharedNode fill:#000,stroke:#000,stroke-width:2px,color:#fff
    classDef tenantNode fill:#f5f5f5,stroke:#000,stroke-width:2px,color:#000
    classDef userNode fill:#e0e0e0,stroke:#000,stroke-width:2px,color:#000
    
    class PUBLIC sharedNode
    class TENANT1,TENANT2,TENANTN tenantNode
    class ABC_USER,XYZ_USER userNode
```

### System Requirements

**Minimum Requirements** (up to 50 users):
- **CPU**: 2 cores
- **RAM**: 4 GB
- **Storage**: 50 GB
- **OS**: Ubuntu 20.04 LTS

**Recommended Setup** (50-500 users):
- **CPU**: 4 cores
- **RAM**: 8 GB
- **Storage**: 200 GB SSD
- **OS**: Ubuntu 22.04 LTS

**High-Performance** (500+ users):
- **CPU**: 8+ cores
- **RAM**: 16+ GB
- **Storage**: 500 GB SSD with separate backup drive
- **Additional**: Consider load balancing and database clustering

### Performance Expectations

Here's what you can expect from GuanYu:
- **Page Load**: Most pages load in under 2 seconds
- **Search Results**: Typically return in less than 0.5 seconds
- **File Uploads**: Process immediately (depends on file size)
- **Concurrent Users**: Handles up to 500 users per tenant smoothly

## 5. System Access and Firewall Requirements (Local Network Only)

### Network Setup for Local Access

Since GuanYu runs on your local network (not on the internet), here's how to configure network access properly:

### Required Ports

| Service | Port | What It's For | Who Needs Access |
|---------|------|---------------|------------------|
| Web Interface | 80 | Main application access | All users on LAN |
| Development | 8000 | Testing/development server | IT staff only |
| Database | 5432 | PostgreSQL database | Server only (blocked externally) |
| Cache | 6379 | Redis cache | Server only (blocked externally) |
| Admin Access | 22 | SSH for maintenance | IT staff only |

### Setting Up Your Firewall

Here's a simple firewall configuration for Ubuntu:

```bash
# Enable the firewall
sudo ufw enable

# Block everything by default
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Allow web access from your local network only
# (Replace 192.168.1.0/24 with your network range)
sudo ufw allow from 192.168.1.0/24 to any port 80
sudo ufw allow from 192.168.1.0/24 to any port 22

# Block database access from outside
sudo ufw deny 5432
sudo ufw deny 6379

# Check your configuration
sudo ufw status
```

### Local Network Security Tips

**Keep It Local:**
- ► No internet exposure needed - everything stays in your network
- ► Use local DNS or hosts file for easy access (e.g., guanyu.local)
- ► Configure your router to block external access to the server

**Access Control:**
- ► Use strong passwords even on local network
- ► Regularly review who has admin access
- ► Consider network segmentation for added security

## 6. Permissions Matrix

### Understanding User Roles

GuanYu uses a role-based permission system. Think of roles as job titles - each one comes with specific abilities in the system.

### The Four Main Roles

#### **[Administrator]** - Full Control
The IT team and system administrators. They can:
- Configure the entire system
- Manage all users and permissions
- Access all data across all modules
- View system logs and audit trails

#### **[Manager]** - Operational Control
Department heads and supervisors. They can:
- Manage workers and documents
- Create and approve most records
- Generate reports
- Cannot change system settings

#### **[User]** - Daily Operations
Regular staff members. They can:
- Add and edit worker information
- Submit documents
- Create invoices and receipts
- View most information (but can't delete)

#### **[Staff]** - Basic Access
New or limited-access users. They can:
- View assigned information
- Limited data entry
- No financial access

### Detailed Permissions Table

Here's exactly what each role can do:

| Feature | Administrator | Manager | User | Staff |
|---------|--------------|---------|------|-------|
| **Worker Management** |
| View Workers | ✓ Yes | ✓ Yes | ✓ Yes | ○ Limited |
| Add Workers | ✓ Yes | ✓ Yes | ✓ Yes | ✗ No |
| Edit Workers | ✓ Yes | ✓ Yes | ✓ Yes | ✗ No |
| Delete Workers | ✓ Yes | ✓ Yes | ✗ No | ✗ No |
| **Documents** |
| View Documents | ✓ Yes | ✓ Yes | ✓ Yes | ○ Limited |
| Upload Documents | ✓ Yes | ✓ Yes | ✓ Yes | ✗ No |
| Delete Documents | ✓ Yes | ✓ Yes | ✗ No | ✗ No |
| **Financial** |
| Create Invoices | ✓ Yes | ✓ Yes | ✓ Yes | ✗ No |
| Process Payments | ✓ Yes | ✗ No | ✓ Yes | ✗ No |
| View Financial Reports | ✓ Yes | ✓ Yes | ○ Limited | ✗ No |
| **System** |
| User Management | ✓ Yes | ✗ No | ✗ No | ✗ No |
| System Settings | ✓ Yes | ✗ No | ✗ No | ✗ No |
| Audit Logs | ✓ All | ○ Own Activity | ○ Own Activity | ✗ No |

**Legend:**
- ✓ = Full Access
- ○ = Limited Access
- ✗ = No Access

### Managing Permissions

To set up or modify permissions:

```bash
# Initial setup (creates all roles)
python manage.py setup_initial_access_control --confirm

# Update permissions (safe to run anytime)
python manage.py generate_access_control --update-permissions
```

## 7. Keyboard Shortcuts

### Quick Navigation

We've added keyboard shortcuts to help power users work faster:

- **Alt + G**: Open global search - find anything quickly

More shortcuts coming soon based on user feedback!

## 8. Data Freshness & Refresh Intervals

### How Often Things Update

Different parts of GuanYu refresh at different rates to balance performance and data freshness:

**Real-Time Updates:**
- Worker status changes - Instant
- Document submissions - Instant
- New notifications - Every 30 seconds

**Regular Updates:**
- Dashboard statistics - Every 5 minutes
- Report data - Cached for 1 hour
- User sessions - 8 hours (auto-logout for security)

**Background Processing:**
- Email notifications - Sent within 1 minute
- File processing - Immediate for small files, queued for large ones
- Audit logs - Written immediately

## 9. Encryption Protocols & Standards

### How We Protect Your Data

Security isn't just a feature - it's fundamental to GuanYu. Here's how we keep your data safe:

```mermaid
%%{init: {'theme':'neutral', 'themeVariables': { 'primaryColor':'#fff', 'primaryTextColor':'#000', 'primaryBorderColor':'#000', 'lineColor':'#000', 'secondaryColor':'#f5f5f5', 'background':'#fff', 'mainBkg':'#fff', 'secondBkg':'#f5f5f5'}}}%%
graph LR
    subgraph "User Input"
        USER[User Uploads File]
        FORM[Enters Data]
    end
    
    subgraph "Protection Layer"
        ENC[AES-256 Encryption]
        KEY[Secret Key]
    end
    
    subgraph "Secure Storage"
        DB[(Encrypted Database)]
        FILES[Encrypted Files]
    end
    
    subgraph "Authorized Access"
        DEC[Decryption]
        VIEW[User Views]
    end
    
    USER --> ENC
    FORM --> ENC
    KEY --> ENC
    ENC --> DB
    ENC --> FILES
    
    DB --> DEC
    FILES --> DEC
    KEY --> DEC
    DEC --> VIEW
    
    classDef default fill:#fff,stroke:#000,stroke-width:2px,color:#000
    classDef inputNode fill:#e0e0e0,stroke:#000,stroke-width:2px,color:#000
    classDef securityNode fill:#000,stroke:#000,stroke-width:2px,color:#fff
    classDef storageNode fill:#f5f5f5,stroke:#000,stroke-width:2px,color:#000
    
    class USER,FORM,VIEW inputNode
    class ENC,DEC,KEY securityNode
    class DB,FILES storageNode
```

### Security Features

**File Protection:**
- All sensitive documents are encrypted with AES-256
- Encrypted files have `.enc` extension
- Original files are securely deleted after encryption

**Database Security:**
- Sensitive fields are encrypted in the database
- Passwords use industry-standard hashing (PBKDF2)
- SQL injection protection built-in

**Session Security:**
- Sessions expire after 8 hours of inactivity
- Secure cookie settings prevent session hijacking
- CSRF tokens protect against cross-site attacks

### Security Checklist

Regular security tasks to keep your system safe:

**Daily:**
- ► Review backup logs for any failures
- ► Check for unusual login attempts

**Weekly:**
- ► Review user access logs
- ► Verify all backups completed successfully

**Monthly:**
- ► Test restore procedure on test server
- ► Review and update user permissions
- ► Check for system updates

**Yearly:**
- ► Rotate encryption keys
- ► Full security audit
- ► Update this documentation

## Getting Help

### Quick Troubleshooting

**System won't start?**
1. Check if PostgreSQL is running: `sudo systemctl status postgresql`
2. Verify Redis is active: `sudo systemctl status redis`
3. Look at logs: `tail -f /var/log/guanyu.log`

**Can't access from other computers?**
1. Check firewall settings: `sudo ufw status`
2. Verify server IP: `ip addr show`
3. Test connection: `ping server-ip` from client

**Backup failed?**
1. Check disk space: `df -h`
2. Verify backup directory exists: `ls -la /backup/`
3. Review backup log: `tail -f /var/log/guanyu_backup.log`

### Support Contacts

For additional help:
- **Documentation**: This guide (bookmark it!)
- **System Administrator**: Your IT team
- **Emergency Recovery**: Follow the disaster recovery steps above

---

## Document Information

**Last Updated**: January 19, 2025  
**Version**: 2.0.0 (Friendly Edition)  
**Maintained By**: GuanYu System Administration Team

*Remember: Good documentation is like a good friend - there when you need it, easy to understand, and always helpful. We hope this guide serves you well!*

**Security Reminder**: Never share passwords, API keys, or encryption keys. Store all sensitive configuration in environment variables, not in code. Stay safe!

## 📄 License

This project is licensed under **Next Generation Technology Co., Ltd.**

---

**Built with ❤️ by Next Generation Technology**

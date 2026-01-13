# GuanYu - Multi-Tenant Worker Management System


## Hosts File (Optional)
```
127.0.0.1 kk.localhost
127.0.0.1 osm.localhost
```

## Setup

```bash
./activate_venv.sh                          # Activate environment (Linux/Mac)
# OR: activate_venv.bat    
# source venv/Scripts/activate               # Windows


pip install -r requirements.txt                             # install all deps
python tenant_setup.py                                      # Setup database & tenants
python manage.py setup_initial_access_control --confirm   # Create users/role/permission

python load_services_clean.py --delete-existing --all
 # Generate ready service charge

python master_data.py                          # Create sample master data (Zone 3H, Buildings B1-B20, Floors, HR Department, Positions)
python master_data.py kk_company               # Create master data for specific tenant

# Populate nationality data for multi-tenant setup
python manage.py populate_nationalities                           # Populate public schema only
python manage.py tenant_command populate_nationalities --schema=kk_company   # Populate kk_company tenant
python manage.py tenant_command populate_nationalities --schema=osm_company  # Populate osm_company tenant

# Development Server Commands
python manage.py runserver 0.0.0.0:8000                                           # HTTP server (port 8000)
source venv/bin/activate && python manage.py runserver_plus --cert-file kk.lyp+4.crt --key-file kk.lyp+4.key 0.0.0.0:8001  # HTTPS server (port 8001)
```

## Access
### HTTP (Port 8000)
- **KK Company**: http://kk.localhost:8000
- **OSM Company**: http://osm.localhost:8000
- **Admin**: http://localhost:8000/admin

### HTTPS (Port 8001)
- **KK Company**: https://kk.lyp:8001
- **OSM Company**: https://osm.lyp:8001
- **Admin**: https://kk.lyp:8001/admin

## Login
- **Admin**: `admin` / `admin123`
- **Managers**: `m1`, `m2` / `manager123`  
- **Users**: `u1-u15` / `user123`


## Master Data Setup

The `master_data.py` script creates sample organizational structure and HR data for testing and development:

```bash
python master_data.py                    # Create master data for first tenant
python master_data.py kk_company         # Create master data for specific tenant
```

**Creates:**
- **Zone 3H** - Main operational zone
- **20 Buildings** - B1 through B20 in Zone 3H
- **400 Floors** - F1 through F20 in each building (20 floors × 20 buildings)
- **HR Department** - Human Resources department
- **7 Worker Positions** - Staff categories (Online, Cleaner, Bodyguard, Driver, Translator, Canteen, Other)

This data is essential for testing the Worker Management, Reports, and Zone/Building/Floor filtering features.

## Nationality Data Setup

The `populate_nationalities` command populates 201 countries and nationalities into the database. Due to multi-tenancy, you need to populate each tenant schema separately:

```bash
# For multi-tenant setup (required for proper functionality)
python manage.py tenant_command populate_nationalities --schema=kk_company   # For KK Company tenant
python manage.py tenant_command populate_nationalities --schema=osm_company  # For OSM Company tenant

# Optional: populate public schema
python manage.py populate_nationalities                                      # For public schema only
```

**Important:** When accessing the application via tenant URLs (e.g., http://kk.localhost:8000), the system uses tenant-specific database schemas. If nationalities appear empty in the web interface, it's likely because the tenant schema hasn't been populated yet.

## Tech Stack
Django 5.2.1 • PostgreSQL • Bootstrap 5
# cPanel Shared Hosting Deployment Guide

## Architecture

This project uses a **shared-resource multi-domain** architecture:

- **Shared:** `vendor/` and `node_modules/` (via symlinks from each site)
- **Per-site:** Everything else — `app/`, `config/`, `routes/`, `resources/`, `database/`, `storage/`, `public/`, `.env`

```
/home/user/laravel-app/              ← Root project (upload here)
├── vendor/                          ← Shared (composer install here only)
├── node_modules/                    ← Shared (npm install here only)
├── public/                          ← Main app's web root
│
└── sites/
    ├── site_1/
    │   ├── vendor → ../../vendor          (symlink)
    │   ├── node_modules → ../../node_modules  (symlink)
    │   ├── public/                        ← site_1's web root (point domain here)
    │   └── ...
    └── site_2/
        ├── vendor → ../../vendor
        ├── node_modules → ../../node_modules
        ├── public/
        └── ...
```

## Initial Deployment

### 1. Upload Project

Upload the entire project to your hosting account:

```bash
# Example: /home/yourusername/laravel-app/
```

### 2. Install Dependencies (Root Only)

```bash
cd /home/yourusername/laravel-app

# Install PHP dependencies
composer install --no-dev --optimize-autoloader

# Install Node dependencies & build root assets
npm install
npm run build
```

### 3. Setup Each Site

```bash
# Run the setup script for each site
chmod +x scripts/setup-site.sh
./scripts/setup-site.sh site_1
./scripts/setup-site.sh site_2
```

This creates the `vendor` and `node_modules` symlinks, initializes `.env`, and creates storage directories.

### 4. Configure Each Site

```bash
# For each site, set up .env, database, etc.
cd sites/site_1
php artisan key:generate
php artisan migrate
php artisan storage:link
npm run build

cd ../site_2
php artisan key:generate
php artisan migrate
php artisan storage:link
npm run build
```

### 5. Point Domains in cPanel

In cPanel → **Domains** (or **Addon Domains** / **Subdomains**):

| Domain | Document Root |
|---|---|
| `main-app.com` | `/home/user/laravel-app/public` |
| `site1.com` | `/home/user/laravel-app/sites/site_1/public` |
| `site2.com` | `/home/user/laravel-app/sites/site_2/public` |

### 6. Set Permissions

```bash
# For each site's storage and cache
chmod -R 775 sites/site_1/storage
chmod -R 775 sites/site_1/bootstrap/cache
chmod -R 775 sites/site_2/storage
chmod -R 775 sites/site_2/bootstrap/cache

# Same for root
chmod -R 775 storage
chmod -R 775 bootstrap/cache
```

## Important Rules

### ✅ Safe Commands (can run from site directories)

```bash
cd sites/site_1

php artisan migrate              # Uses site's own database
php artisan storage:link         # Creates symlink in site's public/
php artisan config:cache         # Caches site's config
php artisan route:cache          # Caches site's routes
php artisan view:cache           # Caches site's views
php artisan queue:work           # Processes site's queues
npm run build                    # Builds site's frontend assets
npm run dev                      # Dev server for site's assets
```

### ❌ Blocked Commands (must run from ROOT directory)

```bash
# These commands are BLOCKED in site directories:
composer install     # → ERROR: Run from root
composer update      # → ERROR: Run from root
composer require     # → ERROR: Run from root
composer remove      # → ERROR: Run from root
npm install          # → ERROR: Run from root

# Run these from root instead:
cd /home/user/laravel-app
composer install
composer require some/package
npm install
npm install some-package
```

## Adding a New Site

1. Copy an existing site as a template:

```bash
cp -r sites/site_1 sites/site_3
rm -rf sites/site_3/vendor sites/site_3/node_modules
rm -f sites/site_3/public/build -r
```

2. Run the setup script:

```bash
./scripts/setup-site.sh site_3
```

3. Configure the new site:

```bash
cd sites/site_3
nano .env                        # Update APP_URL, DB settings, etc.
php artisan key:generate
php artisan migrate
php artisan storage:link
npm run build
```

4. Point domain in cPanel to `sites/site_3/public/`.

## Windows Development (Junctions)

On Windows, use **junctions** instead of symlinks (no admin required):

```cmd
cd C:\Code\laravel-multi-domain
mklink /J sites\site_1\vendor ..\..\vendor
mklink /J sites\site_1\node_modules ..\..\node_modules
```

Or with PowerShell:

```powershell
New-Item -ItemType Junction -Path "sites\site_1\vendor" -Target "vendor"
New-Item -ItemType Junction -Path "sites\site_1\node_modules" -Target "node_modules"
```

## Troubleshooting

### "Class App\... not found"

Each site has a custom autoloader (`bootstrap/autoload.php`) that overrides the Composer autoloader to load `App\` classes from the site's own `app/` directory. Ensure:

1. `bootstrap/autoload.php` exists in the site directory
2. `artisan` and `public/index.php` contain `require` for `bootstrap/autoload.php`

### Symlink Permission Denied

Some cPanel hosts restrict symlinks. Check:

```bash
# Verify symlinks work
ls -la sites/site_1/vendor
# Should show: vendor -> ../../vendor
```

If restricted, contact your host about enabling `FollowSymLinks` in Apache.

### Vite Build Fails

Ensure `node_modules` symlink is correct:

```bash
ls -la sites/site_1/node_modules
# Should show: node_modules -> ../../node_modules
```

If Vite can't resolve modules, check `vite.config.js` has the `resolve.modules` configuration.

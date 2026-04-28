#!/bin/bash

# Build Release Script for Stardust App Backend
# Creates deployment package for AWS EC2

set -e  # Exit on any error

echo "🚀 Starting build process for Stardust App Backend..."

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_status() { echo -e "${GREEN}[INFO]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Clean previous builds
print_status "Cleaning previous builds..."
rm -rf release
mkdir -p release

# Build Backend
print_status "Building App Backend..."
npm install

print_status "Bundling Backend with esbuild..."
npx esbuild src/app.js --bundle --platform=node --target=node18 --outfile=dist/bundle.js --minify

print_status "Creating backend executable from bundle (app.jar)..."
npx pkg dist/bundle.js --targets node18-linux-x64 --output release/app
mv release/app release/app.jar
print_status "App backend executable created: release/app.jar"

# Copy Backend Environment Configuration
if [ -f ".env" ]; then
    cp .env release/.env
    print_status "Backend .env included in release"
else
    print_warning ".env not found - you will need to create it manually on EC2"
fi

# Copy SSL Certificate for RDS
if [ -f "global-bundle.pem" ]; then
    cp global-bundle.pem release/global-bundle.pem
    print_status "RDS SSL Certificate included in release"
else
    print_warning "global-bundle.pem not found - DB connections might fail in prod"
fi

# Copy SQL Migrations
print_status "Copying SQL migrations to release..."
mkdir -p release/sql
if [ -f "../sql_migration.sql" ]; then
    cp ../sql_migration.sql release/sql/
fi
if [ -f "vault_migration_final.sql" ]; then
    cp vault_migration_final.sql release/sql/
fi
if [ -f "inactivity_migration.sql" ]; then
    cp inactivity_migration.sql release/sql/
fi
if [ -f "production_sync.sql" ]; then
    cp production_sync.sql release/sql/
fi
if [ -f "unified_otp_migration.sql" ]; then
    cp unified_otp_migration.sql release/sql/
fi

# Create version info
print_status "Creating version information..."
echo "Build Version: 1.0.0+18" > release/VERSION.txt
echo "Build Date: $(date)" >> release/VERSION.txt
echo "Git Commit: $(git rev-parse HEAD 2>/dev/null || echo 'N/A')" >> release/VERSION.txt

cat > release/DEPLOYMENT_INFO.txt << EOF
Stardust App Backend - Deployment Package (Build 18)
Target: AWS EC2 (stardust-server)
Port: 5099
Service Name: stardust-app

Directory Structure:
├── app.jar                # Backend binary
├── .env                   # Backend credentials (DB/JWT/RDS)
├── global-bundle.pem      # RDS Certificate
└── sql/                   # Database Migrations
    ├── sql_migration.sql
    ├── vault_migration_final.sql
    ├── inactivity_migration.sql
    ├── production_sync.sql
    └── unified_otp_migration.sql

Built on: $(date)
EOF

# Create archive
print_status "Creating deployment archive..."
tar -czf stardust-app-release-$(date +%Y%m%d-%H%M%S).tar.gz release/
print_status "Archive created: stardust-app-release-$(date +%Y%m%d-%H%M%S).tar.gz"

print_status "🎉 Build completed successfully!"
print_status "Release folder: ./release"
print_status "Now you can drag everything from the 'release' folder to your Termius SFTP (mobile-backend)."

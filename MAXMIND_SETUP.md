# MaxMind GeoIP2 Setup Guide

This guide will help you set up MaxMind GeoIP2 database for IP geolocation.

## Step 1: Install Dependencies

```bash
cd server
npm install
```

This will install the `maxmind` package and its types.

## Step 2: Get MaxMind License Key (Free)

1. Go to https://www.maxmind.com/en/geolite2/signup
2. Create a free account
3. After signing up, go to https://www.maxmind.com/en/accounts/current/license-key
4. Copy your license key

## Step 3: Download GeoLite2-City Database

### Option A: Manual Download (Recommended for first time)

1. Go to https://www.maxmind.com/en/accounts/current/geoip/downloads
2. Find "GeoLite2-City" in the list
3. Click "Download GZIP" to download `GeoLite2-City.tar.gz`
4. Extract the archive
5. Find `GeoLite2-City.mmdb` inside the extracted folder
6. Copy it to `server/data/GeoLite2-City.mmdb`

### Option B: Automatic Download (Requires License Key)

1. Set your license key as environment variable:
   ```bash
   export MAXMIND_LICENSE_KEY=your_license_key_here
   ```

2. Run the download script (you may need to implement full extraction):
   ```bash
   node server/scripts/download-maxmind.js
   ```

## Step 4: Verify Setup

1. Start your server:
   ```bash
   cd server
   npm run dev
   ```

2. Check the logs - you should see:
   ```
   MaxMind GeoIP2 database loaded successfully
   ```

3. Test the endpoint:
   ```bash
   curl http://localhost:3000/api/geolocation/location
   ```

## Step 5: Update Database Monthly

MaxMind releases database updates monthly. To update:

1. Download the latest `GeoLite2-City.mmdb` from your MaxMind account
2. Replace the file at `server/data/GeoLite2-City.mmdb`
3. Restart your server

## Notes

- The database file is typically 50-100 MB
- The free GeoLite2 database provides good accuracy for most use cases
- For production with higher accuracy requirements, consider the paid GeoIP2 database
- The database file is excluded from git (see `.gitignore`)

## Troubleshooting

**Error: "MaxMind database not found"**
- Make sure `GeoLite2-City.mmdb` is in `server/data/` directory
- Check file permissions

**Error: "Unable to determine client IP address"**
- The service will return fallback data with null values
- This is expected for localhost/127.0.0.1

**Low accuracy results**
- Consider using the paid GeoIP2 database for better accuracy
- Ensure you're using the latest database version


# MaxMind GeoIP2 Database

This directory should contain the MaxMind GeoLite2-City database file.

## Setup Instructions

1. **Sign up for MaxMind account** (free):
   - Go to https://www.maxmind.com/en/geolite2/signup
   - Create a free account

2. **Download GeoLite2-City database**:
   - Log in to your MaxMind account
   - Navigate to "Download Files" section
   - Download `GeoLite2-City.mmdb`

3. **Place the file**:
   - Copy `GeoLite2-City.mmdb` to this directory: `server/data/`
   - The file should be at: `server/data/GeoLite2-City.mmdb`

4. **Update the database** (recommended monthly):
   - MaxMind releases updates monthly
   - Download the latest version and replace the file
   - The server will automatically reload on restart

## Alternative: Automatic Updates

You can set up a cron job or scheduled task to automatically download updates:

```bash
# Example: Download and update monthly
# Add to crontab: 0 0 1 * * /path/to/update-maxmind.sh
```

## Notes

- The database file is typically 50-100 MB
- The free GeoLite2 database is less accurate than the paid GeoIP2 database
- For production, consider using the paid GeoIP2 database for better accuracy


import maxmind, { CityResponse, Reader } from 'maxmind';
import * as path from 'path';
import * as fs from 'fs';
import axios from 'axios';
import { logger } from '../utils/logger';
import {
    getCallingCode,
    getCurrency,
    getLanguages,
    getEmojiFlag,
    getEmojiUnicode,
    isEUCountry,
} from '../utils/country-data';

let cityLookup: Reader<CityResponse> | null = null;

/**
 * Initialize MaxMind GeoIP2 database
 * Downloads and loads the GeoLite2-City database
 */
export const initializeMaxMind = async (): Promise<void> => {
    try {
        const dbPath = path.join(__dirname, '../../data/GeoLite2-City.mmdb');
        const dbDir = path.dirname(dbPath);

        // Create data directory if it doesn't exist
        if (!fs.existsSync(dbDir)) {
            fs.mkdirSync(dbDir, { recursive: true });
            logger.info('Created data directory for MaxMind database');
        }

        // Check if database file exists
        if (!fs.existsSync(dbPath)) {
            logger.warn(
                'MaxMind database not found. Please download GeoLite2-City.mmdb from https://dev.maxmind.com/geoip/geoip2/geolite2/ and place it in server/data/',
            );
            logger.info('Using fallback: will return basic location data');
            return;
        }

        // Load the database
        cityLookup = await maxmind.open<CityResponse>(dbPath);
        logger.info('MaxMind GeoIP2 database loaded successfully');
    } catch (error) {
        logger.error('Error initializing MaxMind:', error);
        logger.warn('Geolocation service will use fallback mode');
    }
};

/**
 * Reverse geocode coordinates to get detailed address information
 * Uses MaxMind GeoLite2-City.mmdb coordinates (already in Decimal Degrees format)
 */
const reverseGeocode = async (latitude: number, longitude: number): Promise<any> => {
    try {
        // Use OpenStreetMap Nominatim API (free, no API key required)
        const response = await axios.get('https://nominatim.openstreetmap.org/reverse', {
            params: {
                lat: latitude,
                lon: longitude,
                format: 'json',
                addressdetails: 1,
                zoom: 18, // High detail level
            },
            headers: {
                'User-Agent': 'Rotfund-Geolocation-Service/1.0', // Required by Nominatim
            },
            timeout: 5000, // 5 seconds timeout
        });

        if (response.data && response.data.address) {
            const address = response.data.address;
            return {
                formatted_address: response.data.display_name || null,
                house_number: address.house_number || null,
                road: address.road || null,
                neighbourhood: address.neighbourhood || address.suburb || null,
                town: address.town || address.city || address.municipality || null,
                village: address.village || null,
                county: address.county || null,
                state: address.state || address.region || null,
                state_district: address.state_district || null,
                postcode: address.postcode || null,
                country: address.country || null,
                country_code: address.country_code?.toUpperCase() || null,
            };
        }
        return null;
    } catch (error) {
        logger.warn('Reverse geocoding failed:', error instanceof Error ? error.message : 'Unknown error');
        return null;
    }
};

/**
 * Get location data from IP address using MaxMind
 * @param ip - IP address to lookup
 * @param gpsCoordinates - Optional GPS coordinates from device (for high-accuracy reverse geocoding)
 */
export const getLocationFromIP = async (
  ip: string,
  gpsCoordinates?: { latitude: number; longitude: number } | null,
): Promise<any> => {
    if (!cityLookup) {
        logger.warn('MaxMind database not loaded, returning fallback data'); 
        return getFallbackLocation(ip);
    }

    try {
        const result = cityLookup.get(ip);

        if (!result) {
            logger.warn(`No location data found for IP: ${ip}`);
            return getFallbackLocation(ip);
        }

        // Get country code (try country first, then registered_country as fallback)
        const countryCode = result.country?.iso_code || result.registered_country?.iso_code || null;
        
        // Format response to match expected structure
        const locationData: any = {
            ip: ip,
            accuracy_radius: result.location?.accuracy_radius || null,
            is_eu: countryCode ? isEUCountry(countryCode) : false,
            city: result.city?.names?.en || null,
            region: result.subdivisions?.[0]?.names?.en || null,
            region_code: result.subdivisions?.[0]?.iso_code || null,
            region_type: result.subdivisions?.[0]?.names?.en ? 'region' : null,
            country_name: result.country?.names?.en || null,
            country_code: countryCode,
            continent_name: result.continent?.names?.en || null,
            continent_code: result.continent?.code || null,
            latitude: result.location?.latitude || null,
            longitude: result.location?.longitude || null,

            postal: result.postal?.code || null,
            // Use country data utilities for enriched data from our comprehensive country map
            calling_code: countryCode ? getCallingCode(countryCode) : null,
            flag: countryCode
                ? `https://ipdata.co/flags/${countryCode.toLowerCase()}.png`
                : null,
            emoji_flag: countryCode ? getEmojiFlag(countryCode) : null,
            emoji_unicode: countryCode ? getEmojiUnicode(countryCode) : null,
            languages: countryCode ? getLanguages(countryCode) : null,
            currency: countryCode ? getCurrency(countryCode) : null,
            time_zone: result.location?.time_zone
                ? {
                    name: result.location.time_zone,
                    abbr: getTimezoneAbbr(result.location.time_zone),
                    offset: getTimezoneOffset(result.location.time_zone),
                    is_dst: false,
                    current_time: new Date().toISOString(),
                }
                : null,
        };

        // Use GPS coordinates if provided (high accuracy), otherwise use MaxMind coordinates
        const finalLatitude = gpsCoordinates?.latitude || locationData.latitude;
        const finalLongitude = gpsCoordinates?.longitude || locationData.longitude;
        const coordinateSource = gpsCoordinates ? 'gps' : 'maxmind';

        // Update location data with GPS coordinates if provided
        if (gpsCoordinates) {
            locationData.latitude = gpsCoordinates.latitude;
            locationData.longitude = gpsCoordinates.longitude;
            logger.info('Using high-accuracy GPS coordinates from device', {
                lat: gpsCoordinates.latitude,
                lon: gpsCoordinates.longitude,
            });
        }

        // Perform reverse geocoding using coordinates (GPS if available, otherwise MaxMind)
        if (finalLatitude && finalLongitude) {
            try {
                logger.info('Performing reverse geocoding', {
                    lat: finalLatitude,
                    lon: finalLongitude,
                    source: coordinateSource,
                    city: locationData.city,
                });
                
                const addressInfo = await reverseGeocode(
                    finalLatitude,
                    finalLongitude,
                );
                
                if (addressInfo) {
                    // Merge address information into location data
                    locationData.residence = {
                        formatted_address: addressInfo.formatted_address,
                        house_number: addressInfo.house_number,
                        road: addressInfo.road,
                        neighbourhood: addressInfo.neighbourhood,
                        town: addressInfo.town || addressInfo.village || locationData.city,
                        county: addressInfo.county,
                        state: addressInfo.state || locationData.region,
                        state_district: addressInfo.state_district,
                        postcode: addressInfo.postcode || locationData.postal,
                        country: addressInfo.country || locationData.country_name,
                        country_code: addressInfo.country_code || locationData.country_code,
                    };
                    
                    logger.info('Reverse geocoding successful', {
                        town: locationData.residence.town,
                        state: locationData.residence.state,
                        coordinate_source: coordinateSource,
                    });
                }
            } catch (error) {
                logger.warn('Failed to get reverse geocoding data:', error);
            }
        }

        logger.info('Location data retrieved from MaxMind', {
            country: locationData.country_name,
            city: locationData.city,
            has_residence: !!locationData.residence,
        });

        return locationData;
    } catch (error) {
        logger.error('Error getting location from MaxMind:', error);
        return getFallbackLocation(ip);
    }
};

/**
 * Fallback location data when MaxMind is unavailable
 */
const getFallbackLocation = (ip: string): Promise<any> => {
    return Promise.resolve({
        ip: ip,
        is_eu: false,
        city: null,
        region: null,
        region_code: null,
        region_type: null,
        country_name: null,
        country_code: null,
        continent_name: null,
        continent_code: null,
        latitude: null,
        longitude: null,
        postal: null,
        calling_code: null,
        flag: null,
        emoji_flag: null,
        emoji_unicode: null,
        languages: null,
        currency: null,
        time_zone: null,
        residence: null,
    });
};


/**
 * Get timezone abbreviation
 */
const getTimezoneAbbr = (timezone: string): string => {
    // Simplified - you may want to use a timezone library
    const now = new Date();
    const formatter = new Intl.DateTimeFormat('en', {
        timeZone: timezone,
        timeZoneName: 'short',
    });
    const parts = formatter.formatToParts(now);
    const tzName = parts.find((part) => part.type === 'timeZoneName');
    return tzName?.value || 'GMT';
};

/**
 * Get timezone offset
 */
const getTimezoneOffset = (timezone: string): string => {
    const now = new Date();
    const formatter = new Intl.DateTimeFormat('en', {
        timeZone: timezone,
        timeZoneName: 'longOffset',
    });
    const parts = formatter.formatToParts(now);
    const offset = parts.find((part) => part.type === 'timeZoneName');
    return offset?.value || '+0000';
};


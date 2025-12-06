/**
 * Country data utilities
 * Comprehensive mapping of all countries with calling codes, currencies, and languages
 */

export interface CountryData {
  callingCode: string;
  currency: {
    name: string;
    code: string;
    symbol: string;
    native: string;
    plural: string;
  };
  languages: Array<{ name: string; native: string; code: string }>;
}

// Comprehensive country data mapping - All 195+ countries
const countryDataMap: Record<string, CountryData> = {
  // Africa
  DZ: { callingCode: '+213', currency: { name: 'Algerian Dinar', code: 'DZD', symbol: 'د.ج', native: 'د.ج', plural: 'Algerian dinars' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }, { name: 'French', native: 'Français', code: 'fr' }] },
  AO: { callingCode: '+244', currency: { name: 'Angolan Kwanza', code: 'AOA', symbol: 'Kz', native: 'Kz', plural: 'Angolan kwanzas' }, languages: [{ name: 'Portuguese', native: 'Português', code: 'pt' }] },
  BJ: { callingCode: '+229', currency: { name: 'West African CFA Franc', code: 'XOF', symbol: 'CFA', native: 'CFA', plural: 'West African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  BW: { callingCode: '+267', currency: { name: 'Botswana Pula', code: 'BWP', symbol: 'P', native: 'P', plural: 'Botswana pulas' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Tswana', native: 'Setswana', code: 'tn' }] },
  BF: { callingCode: '+226', currency: { name: 'West African CFA Franc', code: 'XOF', symbol: 'CFA', native: 'CFA', plural: 'West African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  BI: { callingCode: '+257', currency: { name: 'Burundian Franc', code: 'BIF', symbol: 'Fr', native: 'Fr', plural: 'Burundian francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }, { name: 'Kirundi', native: 'Ikirundi', code: 'rn' }] },
  CV: { callingCode: '+238', currency: { name: 'Cape Verdean Escudo', code: 'CVE', symbol: 'Esc', native: 'Esc', plural: 'Cape Verdean escudos' }, languages: [{ name: 'Portuguese', native: 'Português', code: 'pt' }] },
  CM: { callingCode: '+237', currency: { name: 'Central African CFA Franc', code: 'XAF', symbol: 'FCFA', native: 'FCFA', plural: 'Central African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }, { name: 'English', native: 'English', code: 'en' }] },
  CF: { callingCode: '+236', currency: { name: 'Central African CFA Franc', code: 'XAF', symbol: 'FCFA', native: 'FCFA', plural: 'Central African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }, { name: 'Sango', native: 'Sängö', code: 'sg' }] },
  TD: { callingCode: '+235', currency: { name: 'Central African CFA Franc', code: 'XAF', symbol: 'FCFA', native: 'FCFA', plural: 'Central African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }, { name: 'Arabic', native: 'العربية', code: 'ar' }] },
  KM: { callingCode: '+269', currency: { name: 'Comorian Franc', code: 'KMF', symbol: 'Fr', native: 'Fr', plural: 'Comorian francs' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }, { name: 'French', native: 'Français', code: 'fr' }, { name: 'Comorian', native: 'Shikomori', code: 'swb' }] },
  CG: { callingCode: '+242', currency: { name: 'Central African CFA Franc', code: 'XAF', symbol: 'FCFA', native: 'FCFA', plural: 'Central African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  CD: { callingCode: '+243', currency: { name: 'Congolese Franc', code: 'CDF', symbol: 'Fr', native: 'Fr', plural: 'Congolese francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  CI: { callingCode: '+225', currency: { name: 'West African CFA Franc', code: 'XOF', symbol: 'CFA', native: 'CFA', plural: 'West African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  DJ: { callingCode: '+253', currency: { name: 'Djiboutian Franc', code: 'DJF', symbol: 'Fr', native: 'Fr', plural: 'Djiboutian francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }, { name: 'Arabic', native: 'العربية', code: 'ar' }] },
  EG: { callingCode: '+20', currency: { name: 'Egyptian Pound', code: 'EGP', symbol: 'ج.م', native: 'ج.م', plural: 'Egyptian pounds' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  GQ: { callingCode: '+240', currency: { name: 'Central African CFA Franc', code: 'XAF', symbol: 'FCFA', native: 'FCFA', plural: 'Central African CFA francs' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }, { name: 'French', native: 'Français', code: 'fr' }, { name: 'Portuguese', native: 'Português', code: 'pt' }] },
  ER: { callingCode: '+291', currency: { name: 'Eritrean Nakfa', code: 'ERN', symbol: 'Nfk', native: 'Nfk', plural: 'Eritrean nakfas' }, languages: [{ name: 'Tigrinya', native: 'ትግርኛ', code: 'ti' }, { name: 'Arabic', native: 'العربية', code: 'ar' }, { name: 'English', native: 'English', code: 'en' }] },
  SZ: { callingCode: '+268', currency: { name: 'Swazi Lilangeni', code: 'SZL', symbol: 'L', native: 'L', plural: 'Swazi emalangeni' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Swati', native: 'SiSwati', code: 'ss' }] },
  ET: { callingCode: '+251', currency: { name: 'Ethiopian Birr', code: 'ETB', symbol: 'Br', native: 'Br', plural: 'Ethiopian birrs' }, languages: [{ name: 'Amharic', native: 'አማርኛ', code: 'am' }] },
  GA: { callingCode: '+241', currency: { name: 'Central African CFA Franc', code: 'XAF', symbol: 'FCFA', native: 'FCFA', plural: 'Central African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  GM: { callingCode: '+220', currency: { name: 'Gambian Dalasi', code: 'GMD', symbol: 'D', native: 'D', plural: 'Gambian dalasis' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  GH: { callingCode: '+233', currency: { name: 'Ghanaian Cedi', code: 'GHS', symbol: 'GH₵', native: 'GH₵', plural: 'Ghanaian cedis' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  GN: { callingCode: '+224', currency: { name: 'Guinean Franc', code: 'GNF', symbol: 'Fr', native: 'Fr', plural: 'Guinean francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  GW: { callingCode: '+245', currency: { name: 'West African CFA Franc', code: 'XOF', symbol: 'CFA', native: 'CFA', plural: 'West African CFA francs' }, languages: [{ name: 'Portuguese', native: 'Português', code: 'pt' }] },
  KE: { callingCode: '+254', currency: { name: 'Kenyan Shilling', code: 'KES', symbol: 'KSh', native: 'KSh', plural: 'Kenyan shillings' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Swahili', native: 'Kiswahili', code: 'sw' }] },
  LS: { callingCode: '+266', currency: { name: 'Lesotho Loti', code: 'LSL', symbol: 'L', native: 'L', plural: 'Lesotho maloti' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Southern Sotho', native: 'Sesotho', code: 'st' }] },
  LR: { callingCode: '+231', currency: { name: 'Liberian Dollar', code: 'LRD', symbol: '$', native: '$', plural: 'Liberian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  LY: { callingCode: '+218', currency: { name: 'Libyan Dinar', code: 'LYD', symbol: 'ل.د', native: 'ل.د', plural: 'Libyan dinars' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  MG: { callingCode: '+261', currency: { name: 'Malagasy Ariary', code: 'MGA', symbol: 'Ar', native: 'Ar', plural: 'Malagasy ariaries' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }, { name: 'Malagasy', native: 'Malagasy', code: 'mg' }] },
  MW: { callingCode: '+265', currency: { name: 'Malawian Kwacha', code: 'MWK', symbol: 'MK', native: 'MK', plural: 'Malawian kwachas' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Chichewa', native: 'Chichewa', code: 'ny' }] },
  ML: { callingCode: '+223', currency: { name: 'West African CFA Franc', code: 'XOF', symbol: 'CFA', native: 'CFA', plural: 'West African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  MR: { callingCode: '+222', currency: { name: 'Mauritanian Ouguiya', code: 'MRU', symbol: 'UM', native: 'UM', plural: 'Mauritanian ouguiyas' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  MU: { callingCode: '+230', currency: { name: 'Mauritian Rupee', code: 'MUR', symbol: '₨', native: '₨', plural: 'Mauritian rupees' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'French', native: 'Français', code: 'fr' }] },
  MA: { callingCode: '+212', currency: { name: 'Moroccan Dirham', code: 'MAD', symbol: 'د.م.', native: 'د.م.', plural: 'Moroccan dirhams' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }, { name: 'Berber', native: 'Tamazight', code: 'ber' }] },
  MZ: { callingCode: '+258', currency: { name: 'Mozambican Metical', code: 'MZN', symbol: 'MT', native: 'MT', plural: 'Mozambican meticals' }, languages: [{ name: 'Portuguese', native: 'Português', code: 'pt' }] },
  NA: { callingCode: '+264', currency: { name: 'Namibian Dollar', code: 'NAD', symbol: '$', native: '$', plural: 'Namibian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  NE: { callingCode: '+227', currency: { name: 'West African CFA Franc', code: 'XOF', symbol: 'CFA', native: 'CFA', plural: 'West African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  NG: { callingCode: '+234', currency: { name: 'Nigerian Naira', code: 'NGN', symbol: '₦', native: '₦', plural: 'Nigerian naira' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  RW: { callingCode: '+250', currency: { name: 'Rwandan Franc', code: 'RWF', symbol: 'Fr', native: 'Fr', plural: 'Rwandan francs' }, languages: [{ name: 'Kinyarwanda', native: 'Ikinyarwanda', code: 'rw' }, { name: 'French', native: 'Français', code: 'fr' }, { name: 'English', native: 'English', code: 'en' }] },
  ST: { callingCode: '+239', currency: { name: 'São Tomé and Príncipe Dobra', code: 'STN', symbol: 'Db', native: 'Db', plural: 'São Tomé and Príncipe dobras' }, languages: [{ name: 'Portuguese', native: 'Português', code: 'pt' }] },
  SN: { callingCode: '+221', currency: { name: 'West African CFA Franc', code: 'XOF', symbol: 'CFA', native: 'CFA', plural: 'West African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  SC: { callingCode: '+248', currency: { name: 'Seychellois Rupee', code: 'SCR', symbol: '₨', native: '₨', plural: 'Seychellois rupees' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }, { name: 'English', native: 'English', code: 'en' }] },
  SL: { callingCode: '+232', currency: { name: 'Sierra Leonean Leone', code: 'SLL', symbol: 'Le', native: 'Le', plural: 'Sierra Leonean leones' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  SO: { callingCode: '+252', currency: { name: 'Somali Shilling', code: 'SOS', symbol: 'Sh', native: 'Sh', plural: 'Somali shillings' }, languages: [{ name: 'Somali', native: 'Soomaali', code: 'so' }, { name: 'Arabic', native: 'العربية', code: 'ar' }] },
  ZA: { callingCode: '+27', currency: { name: 'South African Rand', code: 'ZAR', symbol: 'R', native: 'R', plural: 'South African rand' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Afrikaans', native: 'Afrikaans', code: 'af' }, { name: 'Zulu', native: 'isiZulu', code: 'zu' }, { name: 'Xhosa', native: 'isiXhosa', code: 'xh' }] },
  SS: { callingCode: '+211', currency: { name: 'South Sudanese Pound', code: 'SSP', symbol: '£', native: '£', plural: 'South Sudanese pounds' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  SD: { callingCode: '+249', currency: { name: 'Sudanese Pound', code: 'SDG', symbol: 'ج.س.', native: 'ج.س.', plural: 'Sudanese pounds' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }, { name: 'English', native: 'English', code: 'en' }] },
  TZ: { callingCode: '+255', currency: { name: 'Tanzanian Shilling', code: 'TZS', symbol: 'Sh', native: 'Sh', plural: 'Tanzanian shillings' }, languages: [{ name: 'Swahili', native: 'Kiswahili', code: 'sw' }, { name: 'English', native: 'English', code: 'en' }] },
  TG: { callingCode: '+228', currency: { name: 'West African CFA Franc', code: 'XOF', symbol: 'CFA', native: 'CFA', plural: 'West African CFA francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  TN: { callingCode: '+216', currency: { name: 'Tunisian Dinar', code: 'TND', symbol: 'د.ت', native: 'د.ت', plural: 'Tunisian dinars' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  UG: { callingCode: '+256', currency: { name: 'Ugandan Shilling', code: 'UGX', symbol: 'Sh', native: 'Sh', plural: 'Ugandan shillings' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Swahili', native: 'Kiswahili', code: 'sw' }] },
  EH: { callingCode: '+212', currency: { name: 'Moroccan Dirham', code: 'MAD', symbol: 'د.م.', native: 'د.م.', plural: 'Moroccan dirhams' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }, { name: 'Spanish', native: 'Español', code: 'es' }] },
  ZM: { callingCode: '+260', currency: { name: 'Zambian Kwacha', code: 'ZMW', symbol: 'ZK', native: 'ZK', plural: 'Zambian kwachas' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  ZW: { callingCode: '+263', currency: { name: 'Zimbabwean Dollar', code: 'ZWL', symbol: '$', native: '$', plural: 'Zimbabwean dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Shona', native: 'chiShona', code: 'sn' }, { name: 'Northern Ndebele', native: 'isiNdebele', code: 'nd' }] },
  
  // Asia
  AF: { callingCode: '+93', currency: { name: 'Afghan Afghani', code: 'AFN', symbol: '؋', native: '؋', plural: 'Afghan afghanis' }, languages: [{ name: 'Pashto', native: 'پښتو', code: 'ps' }, { name: 'Dari', native: 'دری', code: 'prs' }] },
  AM: { callingCode: '+374', currency: { name: 'Armenian Dram', code: 'AMD', symbol: '֏', native: '֏', plural: 'Armenian drams' }, languages: [{ name: 'Armenian', native: 'Հայերեն', code: 'hy' }] },
  AZ: { callingCode: '+994', currency: { name: 'Azerbaijani Manat', code: 'AZN', symbol: '₼', native: '₼', plural: 'Azerbaijani manats' }, languages: [{ name: 'Azerbaijani', native: 'Azərbaycan', code: 'az' }] },
  BH: { callingCode: '+973', currency: { name: 'Bahraini Dinar', code: 'BHD', symbol: 'د.ب', native: 'د.ب', plural: 'Bahraini dinars' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  BD: { callingCode: '+880', currency: { name: 'Bangladeshi Taka', code: 'BDT', symbol: '৳', native: '৳', plural: 'Bangladeshi takas' }, languages: [{ name: 'Bengali', native: 'বাংলা', code: 'bn' }] },
  BT: { callingCode: '+975', currency: { name: 'Bhutanese Ngultrum', code: 'BTN', symbol: 'Nu.', native: 'Nu.', plural: 'Bhutanese ngultrums' }, languages: [{ name: 'Dzongkha', native: 'རྫོང་ཁ', code: 'dz' }] },
  BN: { callingCode: '+673', currency: { name: 'Brunei Dollar', code: 'BND', symbol: '$', native: '$', plural: 'Brunei dollars' }, languages: [{ name: 'Malay', native: 'Bahasa Melayu', code: 'ms' }] },
  KH: { callingCode: '+855', currency: { name: 'Cambodian Riel', code: 'KHR', symbol: '៛', native: '៛', plural: 'Cambodian riels' }, languages: [{ name: 'Khmer', native: 'ភាសាខ្មែរ', code: 'km' }] },
  CN: { callingCode: '+86', currency: { name: 'Chinese Yuan', code: 'CNY', symbol: '¥', native: '¥', plural: 'Chinese yuan' }, languages: [{ name: 'Chinese', native: '中文', code: 'zh' }] },
  GE: { callingCode: '+995', currency: { name: 'Georgian Lari', code: 'GEL', symbol: '₾', native: '₾', plural: 'Georgian laris' }, languages: [{ name: 'Georgian', native: 'ქართული', code: 'ka' }] },
  IN: { callingCode: '+91', currency: { name: 'Indian Rupee', code: 'INR', symbol: '₹', native: '₹', plural: 'Indian rupees' }, languages: [{ name: 'Hindi', native: 'हिन्दी', code: 'hi' }, { name: 'English', native: 'English', code: 'en' }] },
  ID: { callingCode: '+62', currency: { name: 'Indonesian Rupiah', code: 'IDR', symbol: 'Rp', native: 'Rp', plural: 'Indonesian rupiahs' }, languages: [{ name: 'Indonesian', native: 'Bahasa Indonesia', code: 'id' }] },
  IR: { callingCode: '+98', currency: { name: 'Iranian Rial', code: 'IRR', symbol: '﷼', native: '﷼', plural: 'Iranian rials' }, languages: [{ name: 'Persian', native: 'فارسی', code: 'fa' }] },
  IQ: { callingCode: '+964', currency: { name: 'Iraqi Dinar', code: 'IQD', symbol: 'د.ع', native: 'د.ع', plural: 'Iraqi dinars' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }, { name: 'Kurdish', native: 'Kurdî', code: 'ku' }] },
  IL: { callingCode: '+972', currency: { name: 'Israeli New Shekel', code: 'ILS', symbol: '₪', native: '₪', plural: 'Israeli new shekels' }, languages: [{ name: 'Hebrew', native: 'עברית', code: 'he' }, { name: 'Arabic', native: 'العربية', code: 'ar' }] },
  JP: { callingCode: '+81', currency: { name: 'Japanese Yen', code: 'JPY', symbol: '¥', native: '¥', plural: 'Japanese yen' }, languages: [{ name: 'Japanese', native: '日本語', code: 'ja' }] },
  JO: { callingCode: '+962', currency: { name: 'Jordanian Dinar', code: 'JOD', symbol: 'د.ا', native: 'د.ا', plural: 'Jordanian dinars' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  KZ: { callingCode: '+7', currency: { name: 'Kazakhstani Tenge', code: 'KZT', symbol: '₸', native: '₸', plural: 'Kazakhstani tenges' }, languages: [{ name: 'Kazakh', native: 'Қазақша', code: 'kk' }, { name: 'Russian', native: 'Русский', code: 'ru' }] },
  KW: { callingCode: '+965', currency: { name: 'Kuwaiti Dinar', code: 'KWD', symbol: 'د.ك', native: 'د.ك', plural: 'Kuwaiti dinars' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  KG: { callingCode: '+996', currency: { name: 'Kyrgystani Som', code: 'KGS', symbol: 'сом', native: 'сом', plural: 'Kyrgystani soms' }, languages: [{ name: 'Kyrgyz', native: 'Кыргызча', code: 'ky' }, { name: 'Russian', native: 'Русский', code: 'ru' }] },
  LA: { callingCode: '+856', currency: { name: 'Laotian Kip', code: 'LAK', symbol: '₭', native: '₭', plural: 'Laotian kips' }, languages: [{ name: 'Lao', native: 'ລາວ', code: 'lo' }] },
  LB: { callingCode: '+961', currency: { name: 'Lebanese Pound', code: 'LBP', symbol: 'ل.ل', native: 'ل.ل', plural: 'Lebanese pounds' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }, { name: 'French', native: 'Français', code: 'fr' }] },
  MY: { callingCode: '+60', currency: { name: 'Malaysian Ringgit', code: 'MYR', symbol: 'RM', native: 'RM', plural: 'Malaysian ringgits' }, languages: [{ name: 'Malay', native: 'Bahasa Melayu', code: 'ms' }] },
  MV: { callingCode: '+960', currency: { name: 'Maldivian Rufiyaa', code: 'MVR', symbol: 'Rf', native: 'Rf', plural: 'Maldivian rufiyaas' }, languages: [{ name: 'Dhivehi', native: 'ދިވެހި', code: 'dv' }] },
  MN: { callingCode: '+976', currency: { name: 'Mongolian Tugrik', code: 'MNT', symbol: '₮', native: '₮', plural: 'Mongolian tugriks' }, languages: [{ name: 'Mongolian', native: 'Монгол', code: 'mn' }] },
  MM: { callingCode: '+95', currency: { name: 'Myanmar Kyat', code: 'MMK', symbol: 'K', native: 'K', plural: 'Myanmar kyats' }, languages: [{ name: 'Burmese', native: 'မြန်မာ', code: 'my' }] },
  NP: { callingCode: '+977', currency: { name: 'Nepalese Rupee', code: 'NPR', symbol: '₨', native: '₨', plural: 'Nepalese rupees' }, languages: [{ name: 'Nepali', native: 'नेपाली', code: 'ne' }] },
  KP: { callingCode: '+850', currency: { name: 'North Korean Won', code: 'KPW', symbol: '₩', native: '₩', plural: 'North Korean won' }, languages: [{ name: 'Korean', native: '한국어', code: 'ko' }] },
  OM: { callingCode: '+968', currency: { name: 'Omani Rial', code: 'OMR', symbol: 'ر.ع.', native: 'ر.ع.', plural: 'Omani rials' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  PK: { callingCode: '+92', currency: { name: 'Pakistani Rupee', code: 'PKR', symbol: '₨', native: '₨', plural: 'Pakistani rupees' }, languages: [{ name: 'Urdu', native: 'اردو', code: 'ur' }, { name: 'English', native: 'English', code: 'en' }] },
  PS: { callingCode: '+970', currency: { name: 'Israeli New Shekel', code: 'ILS', symbol: '₪', native: '₪', plural: 'Israeli new shekels' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  PH: { callingCode: '+63', currency: { name: 'Philippine Peso', code: 'PHP', symbol: '₱', native: '₱', plural: 'Philippine pesos' }, languages: [{ name: 'Filipino', native: 'Filipino', code: 'fil' }, { name: 'English', native: 'English', code: 'en' }] },
  QA: { callingCode: '+974', currency: { name: 'Qatari Rial', code: 'QAR', symbol: 'ر.ق', native: 'ر.ق', plural: 'Qatari rials' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  SA: { callingCode: '+966', currency: { name: 'Saudi Riyal', code: 'SAR', symbol: 'ر.س', native: 'ر.س', plural: 'Saudi riyals' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  SG: { callingCode: '+65', currency: { name: 'Singapore Dollar', code: 'SGD', symbol: '$', native: '$', plural: 'Singapore dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Malay', native: 'Bahasa Melayu', code: 'ms' }, { name: 'Chinese', native: '中文', code: 'zh' }, { name: 'Tamil', native: 'தமிழ்', code: 'ta' }] },
  KR: { callingCode: '+82', currency: { name: 'South Korean Won', code: 'KRW', symbol: '₩', native: '₩', plural: 'South Korean won' }, languages: [{ name: 'Korean', native: '한국어', code: 'ko' }] },
  LK: { callingCode: '+94', currency: { name: 'Sri Lankan Rupee', code: 'LKR', symbol: 'Rs', native: 'Rs', plural: 'Sri Lankan rupees' }, languages: [{ name: 'Sinhala', native: 'සිංහල', code: 'si' }, { name: 'Tamil', native: 'தமிழ்', code: 'ta' }] },
  SY: { callingCode: '+963', currency: { name: 'Syrian Pound', code: 'SYP', symbol: '£', native: '£', plural: 'Syrian pounds' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  TW: { callingCode: '+886', currency: { name: 'New Taiwan Dollar', code: 'TWD', symbol: '$', native: '$', plural: 'New Taiwan dollars' }, languages: [{ name: 'Chinese', native: '中文', code: 'zh' }] },
  TJ: { callingCode: '+992', currency: { name: 'Tajikistani Somoni', code: 'TJS', symbol: 'ЅМ', native: 'ЅМ', plural: 'Tajikistani somonis' }, languages: [{ name: 'Tajik', native: 'Тоҷикӣ', code: 'tg' }] },
  TH: { callingCode: '+66', currency: { name: 'Thai Baht', code: 'THB', symbol: '฿', native: '฿', plural: 'Thai baht' }, languages: [{ name: 'Thai', native: 'ไทย', code: 'th' }] },
  TL: { callingCode: '+670', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'Portuguese', native: 'Português', code: 'pt' }, { name: 'Tetum', native: 'Tetum', code: 'tet' }] },
  TR: { callingCode: '+90', currency: { name: 'Turkish Lira', code: 'TRY', symbol: '₺', native: '₺', plural: 'Turkish lira' }, languages: [{ name: 'Turkish', native: 'Türkçe', code: 'tr' }] },
  TM: { callingCode: '+993', currency: { name: 'Turkmenistani Manat', code: 'TMT', symbol: 'm', native: 'm', plural: 'Turkmenistani manats' }, languages: [{ name: 'Turkmen', native: 'Türkmen', code: 'tk' }] },
  AE: { callingCode: '+971', currency: { name: 'UAE Dirham', code: 'AED', symbol: 'د.إ', native: 'د.إ', plural: 'UAE dirhams' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  UZ: { callingCode: '+998', currency: { name: 'Uzbekistani Som', code: 'UZS', symbol: 'so\'m', native: 'so\'m', plural: 'Uzbekistani som' }, languages: [{ name: 'Uzbek', native: 'Oʻzbek', code: 'uz' }] },
  VN: { callingCode: '+84', currency: { name: 'Vietnamese Dong', code: 'VND', symbol: '₫', native: '₫', plural: 'Vietnamese dong' }, languages: [{ name: 'Vietnamese', native: 'Tiếng Việt', code: 'vi' }] },
  YE: { callingCode: '+967', currency: { name: 'Yemeni Rial', code: 'YER', symbol: '﷼', native: '﷼', plural: 'Yemeni rials' }, languages: [{ name: 'Arabic', native: 'العربية', code: 'ar' }] },
  
  // Europe
  AL: { callingCode: '+355', currency: { name: 'Albanian Lek', code: 'ALL', symbol: 'L', native: 'L', plural: 'Albanian lekë' }, languages: [{ name: 'Albanian', native: 'Shqip', code: 'sq' }] },
  AD: { callingCode: '+376', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Catalan', native: 'Català', code: 'ca' }] },
  AT: { callingCode: '+43', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'German', native: 'Deutsch', code: 'de' }] },
  BY: { callingCode: '+375', currency: { name: 'Belarusian Ruble', code: 'BYN', symbol: 'Br', native: 'Br', plural: 'Belarusian rubles' }, languages: [{ name: 'Belarusian', native: 'Беларуская', code: 'be' }, { name: 'Russian', native: 'Русский', code: 'ru' }] },
  BE: { callingCode: '+32', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Dutch', native: 'Nederlands', code: 'nl' }, { name: 'French', native: 'Français', code: 'fr' }, { name: 'German', native: 'Deutsch', code: 'de' }] },
  BA: { callingCode: '+387', currency: { name: 'Bosnia-Herzegovina Convertible Mark', code: 'BAM', symbol: 'КМ', native: 'КМ', plural: 'Bosnia-Herzegovina convertible marks' }, languages: [{ name: 'Bosnian', native: 'Bosanski', code: 'bs' }, { name: 'Croatian', native: 'Hrvatski', code: 'hr' }, { name: 'Serbian', native: 'Српски', code: 'sr' }] },
  BG: { callingCode: '+359', currency: { name: 'Bulgarian Lev', code: 'BGN', symbol: 'лв', native: 'лв', plural: 'Bulgarian leva' }, languages: [{ name: 'Bulgarian', native: 'Български', code: 'bg' }] },
  HR: { callingCode: '+385', currency: { name: 'Croatian Kuna', code: 'HRK', symbol: 'kn', native: 'kn', plural: 'Croatian kunas' }, languages: [{ name: 'Croatian', native: 'Hrvatski', code: 'hr' }] },
  CY: { callingCode: '+357', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Greek', native: 'Ελληνικά', code: 'el' }, { name: 'Turkish', native: 'Türkçe', code: 'tr' }] },
  CZ: { callingCode: '+420', currency: { name: 'Czech Koruna', code: 'CZK', symbol: 'Kč', native: 'Kč', plural: 'Czech korunas' }, languages: [{ name: 'Czech', native: 'Čeština', code: 'cs' }] },
  DK: { callingCode: '+45', currency: { name: 'Danish Krone', code: 'DKK', symbol: 'kr', native: 'kr', plural: 'Danish kroner' }, languages: [{ name: 'Danish', native: 'Dansk', code: 'da' }] },
  EE: { callingCode: '+372', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Estonian', native: 'Eesti', code: 'et' }] },
  FI: { callingCode: '+358', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Finnish', native: 'Suomi', code: 'fi' }, { name: 'Swedish', native: 'Svenska', code: 'sv' }] },
  FR: { callingCode: '+33', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  DE: { callingCode: '+49', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'German', native: 'Deutsch', code: 'de' }] },
  GR: { callingCode: '+30', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Greek', native: 'Ελληνικά', code: 'el' }] },
  HU: { callingCode: '+36', currency: { name: 'Hungarian Forint', code: 'HUF', symbol: 'Ft', native: 'Ft', plural: 'Hungarian forints' }, languages: [{ name: 'Hungarian', native: 'Magyar', code: 'hu' }] },
  IS: { callingCode: '+354', currency: { name: 'Icelandic Króna', code: 'ISK', symbol: 'kr', native: 'kr', plural: 'Icelandic krónur' }, languages: [{ name: 'Icelandic', native: 'Íslenska', code: 'is' }] },
  IE: { callingCode: '+353', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Irish', native: 'Gaeilge', code: 'ga' }, { name: 'English', native: 'English', code: 'en' }] },
  IT: { callingCode: '+39', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Italian', native: 'Italiano', code: 'it' }] },
  LV: { callingCode: '+371', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Latvian', native: 'Latviešu', code: 'lv' }] },
  LI: { callingCode: '+423', currency: { name: 'Swiss Franc', code: 'CHF', symbol: 'Fr', native: 'Fr', plural: 'Swiss francs' }, languages: [{ name: 'German', native: 'Deutsch', code: 'de' }] },
  LT: { callingCode: '+370', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Lithuanian', native: 'Lietuvių', code: 'lt' }] },
  LU: { callingCode: '+352', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }, { name: 'German', native: 'Deutsch', code: 'de' }, { name: 'Luxembourgish', native: 'Lëtzebuergesch', code: 'lb' }] },
  MT: { callingCode: '+356', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Maltese', native: 'Malti', code: 'mt' }, { name: 'English', native: 'English', code: 'en' }] },
  MD: { callingCode: '+373', currency: { name: 'Moldovan Leu', code: 'MDL', symbol: 'L', native: 'L', plural: 'Moldovan lei' }, languages: [{ name: 'Romanian', native: 'Română', code: 'ro' }] },
  MC: { callingCode: '+377', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  ME: { callingCode: '+382', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Montenegrin', native: 'Crnogorski', code: 'sr' }] },
  NL: { callingCode: '+31', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Dutch', native: 'Nederlands', code: 'nl' }] },
  MK: { callingCode: '+389', currency: { name: 'Macedonian Denar', code: 'MKD', symbol: 'ден', native: 'ден', plural: 'Macedonian denari' }, languages: [{ name: 'Macedonian', native: 'Македонски', code: 'mk' }] },
  NO: { callingCode: '+47', currency: { name: 'Norwegian Krone', code: 'NOK', symbol: 'kr', native: 'kr', plural: 'Norwegian kroner' }, languages: [{ name: 'Norwegian', native: 'Norsk', code: 'no' }] },
  PL: { callingCode: '+48', currency: { name: 'Polish Zloty', code: 'PLN', symbol: 'zł', native: 'zł', plural: 'Polish zlotys' }, languages: [{ name: 'Polish', native: 'Polski', code: 'pl' }] },
  PT: { callingCode: '+351', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Portuguese', native: 'Português', code: 'pt' }] },
  RO: { callingCode: '+40', currency: { name: 'Romanian Leu', code: 'RON', symbol: 'lei', native: 'lei', plural: 'Romanian lei' }, languages: [{ name: 'Romanian', native: 'Română', code: 'ro' }] },
  RU: { callingCode: '+7', currency: { name: 'Russian Ruble', code: 'RUB', symbol: '₽', native: '₽', plural: 'Russian rubles' }, languages: [{ name: 'Russian', native: 'Русский', code: 'ru' }] },
  SM: { callingCode: '+378', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Italian', native: 'Italiano', code: 'it' }] },
  RS: { callingCode: '+381', currency: { name: 'Serbian Dinar', code: 'RSD', symbol: 'дин', native: 'дин', plural: 'Serbian dinars' }, languages: [{ name: 'Serbian', native: 'Српски', code: 'sr' }] },
  SK: { callingCode: '+421', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Slovak', native: 'Slovenčina', code: 'sk' }] },
  SI: { callingCode: '+386', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Slovenian', native: 'Slovenščina', code: 'sl' }] },
  ES: { callingCode: '+34', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  SE: { callingCode: '+46', currency: { name: 'Swedish Krona', code: 'SEK', symbol: 'kr', native: 'kr', plural: 'Swedish kronor' }, languages: [{ name: 'Swedish', native: 'Svenska', code: 'sv' }] },
  CH: { callingCode: '+41', currency: { name: 'Swiss Franc', code: 'CHF', symbol: 'Fr', native: 'Fr', plural: 'Swiss francs' }, languages: [{ name: 'German', native: 'Deutsch', code: 'de' }, { name: 'French', native: 'Français', code: 'fr' }, { name: 'Italian', native: 'Italiano', code: 'it' }, { name: 'Romansh', native: 'Rumantsch', code: 'rm' }] },
  UA: { callingCode: '+380', currency: { name: 'Ukrainian Hryvnia', code: 'UAH', symbol: '₴', native: '₴', plural: 'Ukrainian hryvnias' }, languages: [{ name: 'Ukrainian', native: 'Українська', code: 'uk' }] },
  GB: { callingCode: '+44', currency: { name: 'British Pound', code: 'GBP', symbol: '£', native: '£', plural: 'British pounds' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  VA: { callingCode: '+39', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Italian', native: 'Italiano', code: 'it' }, { name: 'Latin', native: 'Latina', code: 'la' }] },
  XK: { callingCode: '+383', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'Albanian', native: 'Shqip', code: 'sq' }, { name: 'Serbian', native: 'Српски', code: 'sr' }] },
  
  // North America
  US: { callingCode: '+1', currency: { name: 'United States Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  AG: { callingCode: '+1', currency: { name: 'East Caribbean Dollar', code: 'XCD', symbol: '$', native: '$', plural: 'East Caribbean dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  BS: { callingCode: '+1', currency: { name: 'Bahamian Dollar', code: 'BSD', symbol: '$', native: '$', plural: 'Bahamian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  BB: { callingCode: '+1', currency: { name: 'Barbadian Dollar', code: 'BBD', symbol: '$', native: '$', plural: 'Barbadian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  BZ: { callingCode: '+501', currency: { name: 'Belize Dollar', code: 'BZD', symbol: '$', native: '$', plural: 'Belize dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Spanish', native: 'Español', code: 'es' }] },
  CA: { callingCode: '+1', currency: { name: 'Canadian Dollar', code: 'CAD', symbol: '$', native: '$', plural: 'Canadian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'French', native: 'Français', code: 'fr' }] },
  CR: { callingCode: '+506', currency: { name: 'Costa Rican Colón', code: 'CRC', symbol: '₡', native: '₡', plural: 'Costa Rican colóns' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  CU: { callingCode: '+53', currency: { name: 'Cuban Peso', code: 'CUP', symbol: '$', native: '$', plural: 'Cuban pesos' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  DM: { callingCode: '+1', currency: { name: 'East Caribbean Dollar', code: 'XCD', symbol: '$', native: '$', plural: 'East Caribbean dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  DO: { callingCode: '+1', currency: { name: 'Dominican Peso', code: 'DOP', symbol: '$', native: '$', plural: 'Dominican pesos' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  SV: { callingCode: '+503', currency: { name: 'Salvadoran Colón', code: 'SVC', symbol: '₡', native: '₡', plural: 'Salvadoran colóns' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  GD: { callingCode: '+1', currency: { name: 'East Caribbean Dollar', code: 'XCD', symbol: '$', native: '$', plural: 'East Caribbean dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  GT: { callingCode: '+502', currency: { name: 'Guatemalan Quetzal', code: 'GTQ', symbol: 'Q', native: 'Q', plural: 'Guatemalan quetzals' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  HT: { callingCode: '+509', currency: { name: 'Haitian Gourde', code: 'HTG', symbol: 'G', native: 'G', plural: 'Haitian gourdes' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }, { name: 'Haitian Creole', native: 'Kreyòl ayisyen', code: 'ht' }] },
  HN: { callingCode: '+504', currency: { name: 'Honduran Lempira', code: 'HNL', symbol: 'L', native: 'L', plural: 'Honduran lempiras' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  JM: { callingCode: '+1', currency: { name: 'Jamaican Dollar', code: 'JMD', symbol: '$', native: '$', plural: 'Jamaican dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  MX: { callingCode: '+52', currency: { name: 'Mexican Peso', code: 'MXN', symbol: '$', native: '$', plural: 'Mexican pesos' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  NI: { callingCode: '+505', currency: { name: 'Nicaraguan Córdoba', code: 'NIO', symbol: 'C$', native: 'C$', plural: 'Nicaraguan córdobas' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  PA: { callingCode: '+507', currency: { name: 'Panamanian Balboa', code: 'PAB', symbol: 'B/.', native: 'B/.', plural: 'Panamanian balboas' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  KN: { callingCode: '+1', currency: { name: 'East Caribbean Dollar', code: 'XCD', symbol: '$', native: '$', plural: 'East Caribbean dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  LC: { callingCode: '+1', currency: { name: 'East Caribbean Dollar', code: 'XCD', symbol: '$', native: '$', plural: 'East Caribbean dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  VC: { callingCode: '+1', currency: { name: 'East Caribbean Dollar', code: 'XCD', symbol: '$', native: '$', plural: 'East Caribbean dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  TT: { callingCode: '+1', currency: { name: 'Trinidad & Tobago Dollar', code: 'TTD', symbol: '$', native: '$', plural: 'Trinidad & Tobago dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  
  // South America
  AR: { callingCode: '+54', currency: { name: 'Argentine Peso', code: 'ARS', symbol: '$', native: '$', plural: 'Argentine pesos' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  BO: { callingCode: '+591', currency: { name: 'Bolivian Boliviano', code: 'BOB', symbol: 'Bs.', native: 'Bs.', plural: 'Bolivian bolivianos' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }, { name: 'Quechua', native: 'Runa Simi', code: 'qu' }, { name: 'Aymara', native: 'Aymar aru', code: 'ay' }] },
  BR: { callingCode: '+55', currency: { name: 'Brazilian Real', code: 'BRL', symbol: 'R$', native: 'R$', plural: 'Brazilian reals' }, languages: [{ name: 'Portuguese', native: 'Português', code: 'pt' }] },
  CL: { callingCode: '+56', currency: { name: 'Chilean Peso', code: 'CLP', symbol: '$', native: '$', plural: 'Chilean pesos' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  CO: { callingCode: '+57', currency: { name: 'Colombian Peso', code: 'COP', symbol: '$', native: '$', plural: 'Colombian pesos' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  EC: { callingCode: '+593', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  FK: { callingCode: '+500', currency: { name: 'Falkland Islands Pound', code: 'FKP', symbol: '£', native: '£', plural: 'Falkland Islands pounds' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  GF: { callingCode: '+594', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  GY: { callingCode: '+592', currency: { name: 'Guyanese Dollar', code: 'GYD', symbol: '$', native: '$', plural: 'Guyanese dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  PY: { callingCode: '+595', currency: { name: 'Paraguayan Guaraní', code: 'PYG', symbol: '₲', native: '₲', plural: 'Paraguayan guaranís' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }, { name: 'Guaraní', native: 'Avañe\'ẽ', code: 'gn' }] },
  PE: { callingCode: '+51', currency: { name: 'Peruvian Sol', code: 'PEN', symbol: 'S/', native: 'S/', plural: 'Peruvian soles' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }, { name: 'Quechua', native: 'Runa Simi', code: 'qu' }] },
  SR: { callingCode: '+597', currency: { name: 'Surinamese Dollar', code: 'SRD', symbol: '$', native: '$', plural: 'Surinamese dollars' }, languages: [{ name: 'Dutch', native: 'Nederlands', code: 'nl' }] },
  UY: { callingCode: '+598', currency: { name: 'Uruguayan Peso', code: 'UYU', symbol: '$', native: '$', plural: 'Uruguayan pesos' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  VE: { callingCode: '+58', currency: { name: 'Venezuelan Bolívar', code: 'VES', symbol: 'Bs.S', native: 'Bs.S', plural: 'Venezuelan bolívars' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }] },
  
  // Oceania
  AU: { callingCode: '+61', currency: { name: 'Australian Dollar', code: 'AUD', symbol: '$', native: '$', plural: 'Australian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  FJ: { callingCode: '+679', currency: { name: 'Fijian Dollar', code: 'FJD', symbol: '$', native: '$', plural: 'Fijian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Fijian', native: 'Vosa Vakaviti', code: 'fj' }] },
  KI: { callingCode: '+686', currency: { name: 'Australian Dollar', code: 'AUD', symbol: '$', native: '$', plural: 'Australian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Gilbertese', native: 'Taetae ni Kiribati', code: 'gil' }] },
  MH: { callingCode: '+692', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Marshallese', native: 'Kajin M̧ajeļ', code: 'mh' }] },
  FM: { callingCode: '+691', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  NR: { callingCode: '+674', currency: { name: 'Australian Dollar', code: 'AUD', symbol: '$', native: '$', plural: 'Australian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Nauruan', native: 'Dorerin Naoero', code: 'na' }] },
  NZ: { callingCode: '+64', currency: { name: 'New Zealand Dollar', code: 'NZD', symbol: '$', native: '$', plural: 'New Zealand dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Māori', native: 'Te Reo Māori', code: 'mi' }] },
  PW: { callingCode: '+680', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Palauan', native: 'Tekoi er a Belau', code: 'pau' }] },
  PG: { callingCode: '+675', currency: { name: 'Papua New Guinean Kina', code: 'PGK', symbol: 'K', native: 'K', plural: 'Papua New Guinean kina' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Tok Pisin', native: 'Tok Pisin', code: 'tpi' }] },
  WS: { callingCode: '+685', currency: { name: 'Samoan Tālā', code: 'WST', symbol: 'T', native: 'T', plural: 'Samoan tālā' }, languages: [{ name: 'Samoan', native: 'Gagana Samoa', code: 'sm' }, { name: 'English', native: 'English', code: 'en' }] },
  SB: { callingCode: '+677', currency: { name: 'Solomon Islands Dollar', code: 'SBD', symbol: '$', native: '$', plural: 'Solomon Islands dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  TO: { callingCode: '+676', currency: { name: 'Tongan Paʻanga', code: 'TOP', symbol: 'T$', native: 'T$', plural: 'Tongan paʻanga' }, languages: [{ name: 'Tongan', native: 'Lea faka-Tonga', code: 'to' }, { name: 'English', native: 'English', code: 'en' }] },
  TV: { callingCode: '+688', currency: { name: 'Australian Dollar', code: 'AUD', symbol: '$', native: '$', plural: 'Australian dollars' }, languages: [{ name: 'Tuvaluan', native: 'Te \'gana Tuvalu', code: 'tvl' }, { name: 'English', native: 'English', code: 'en' }] },
  VU: { callingCode: '+678', currency: { name: 'Vanuatu Vatu', code: 'VUV', symbol: 'Vt', native: 'Vt', plural: 'Vanuatu vatus' }, languages: [{ name: 'Bislama', native: 'Bislama', code: 'bi' }, { name: 'English', native: 'English', code: 'en' }, { name: 'French', native: 'Français', code: 'fr' }] },
  
  // Additional territories and dependencies
  AS: { callingCode: '+1', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Samoan', native: 'Gagana Samoa', code: 'sm' }] },
  AI: { callingCode: '+1', currency: { name: 'East Caribbean Dollar', code: 'XCD', symbol: '$', native: '$', plural: 'East Caribbean dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  AW: { callingCode: '+297', currency: { name: 'Aruban Florin', code: 'AWG', symbol: 'ƒ', native: 'ƒ', plural: 'Aruban florins' }, languages: [{ name: 'Dutch', native: 'Nederlands', code: 'nl' }, { name: 'Papiamento', native: 'Papiamento', code: 'pap' }] },
  BM: { callingCode: '+1', currency: { name: 'Bermudian Dollar', code: 'BMD', symbol: '$', native: '$', plural: 'Bermudian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  VG: { callingCode: '+1', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  KY: { callingCode: '+1', currency: { name: 'Cayman Islands Dollar', code: 'KYD', symbol: '$', native: '$', plural: 'Cayman Islands dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  CX: { callingCode: '+61', currency: { name: 'Australian Dollar', code: 'AUD', symbol: '$', native: '$', plural: 'Australian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  CC: { callingCode: '+61', currency: { name: 'Australian Dollar', code: 'AUD', symbol: '$', native: '$', plural: 'Australian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  CK: { callingCode: '+682', currency: { name: 'New Zealand Dollar', code: 'NZD', symbol: '$', native: '$', plural: 'New Zealand dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Cook Islands Māori', native: 'Māori', code: 'mi' }] },
  FO: { callingCode: '+298', currency: { name: 'Danish Krone', code: 'DKK', symbol: 'kr', native: 'kr', plural: 'Danish kroner' }, languages: [{ name: 'Faroese', native: 'Føroyskt', code: 'fo' }] },
  GI: { callingCode: '+350', currency: { name: 'Gibraltar Pound', code: 'GIP', symbol: '£', native: '£', plural: 'Gibraltar pounds' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  GL: { callingCode: '+299', currency: { name: 'Danish Krone', code: 'DKK', symbol: 'kr', native: 'kr', plural: 'Danish kroner' }, languages: [{ name: 'Greenlandic', native: 'Kalaallisut', code: 'kl' }] },
  GP: { callingCode: '+590', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  GU: { callingCode: '+1', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Chamorro', native: 'Chamoru', code: 'ch' }] },
  HK: { callingCode: '+852', currency: { name: 'Hong Kong Dollar', code: 'HKD', symbol: '$', native: '$', plural: 'Hong Kong dollars' }, languages: [{ name: 'Chinese', native: '中文', code: 'zh' }, { name: 'English', native: 'English', code: 'en' }] },
  MO: { callingCode: '+853', currency: { name: 'Macanese Pataca', code: 'MOP', symbol: 'P', native: 'P', plural: 'Macanese patacas' }, languages: [{ name: 'Chinese', native: '中文', code: 'zh' }, { name: 'Portuguese', native: 'Português', code: 'pt' }] },
  MQ: { callingCode: '+596', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  YT: { callingCode: '+262', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  NC: { callingCode: '+687', currency: { name: 'CFP Franc', code: 'XPF', symbol: 'Fr', native: 'Fr', plural: 'CFP francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  NF: { callingCode: '+672', currency: { name: 'Australian Dollar', code: 'AUD', symbol: '$', native: '$', plural: 'Australian dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  MP: { callingCode: '+1', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Chamorro', native: 'Chamoru', code: 'ch' }] },
  PN: { callingCode: '+64', currency: { name: 'New Zealand Dollar', code: 'NZD', symbol: '$', native: '$', plural: 'New Zealand dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  PR: { callingCode: '+1', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'Spanish', native: 'Español', code: 'es' }, { name: 'English', native: 'English', code: 'en' }] },
  RE: { callingCode: '+262', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  BL: { callingCode: '+590', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  MF: { callingCode: '+590', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  PM: { callingCode: '+508', currency: { name: 'Euro', code: 'EUR', symbol: '€', native: '€', plural: 'euros' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
  SH: { callingCode: '+290', currency: { name: 'Saint Helena Pound', code: 'SHP', symbol: '£', native: '£', plural: 'Saint Helena pounds' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  GS: { callingCode: '+500', currency: { name: 'British Pound', code: 'GBP', symbol: '£', native: '£', plural: 'British pounds' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  SJ: { callingCode: '+47', currency: { name: 'Norwegian Krone', code: 'NOK', symbol: 'kr', native: 'kr', plural: 'Norwegian kroner' }, languages: [{ name: 'Norwegian', native: 'Norsk', code: 'no' }] },
  SX: { callingCode: '+1', currency: { name: 'Netherlands Antillean Guilder', code: 'ANG', symbol: 'ƒ', native: 'ƒ', plural: 'Netherlands Antillean guilders' }, languages: [{ name: 'Dutch', native: 'Nederlands', code: 'nl' }, { name: 'English', native: 'English', code: 'en' }] },
  TC: { callingCode: '+1', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  TK: { callingCode: '+690', currency: { name: 'New Zealand Dollar', code: 'NZD', symbol: '$', native: '$', plural: 'New Zealand dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }, { name: 'Tokelauan', native: 'Tokelau', code: 'tkl' }] },
  UM: { callingCode: '+1', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  VI: { callingCode: '+1', currency: { name: 'US Dollar', code: 'USD', symbol: '$', native: '$', plural: 'US dollars' }, languages: [{ name: 'English', native: 'English', code: 'en' }] },
  WF: { callingCode: '+681', currency: { name: 'CFP Franc', code: 'XPF', symbol: 'Fr', native: 'Fr', plural: 'CFP francs' }, languages: [{ name: 'French', native: 'Français', code: 'fr' }] },
};

export const getCountryData = (isoCode: string): CountryData | null => {
  return countryDataMap[isoCode.toUpperCase()] || null;
};

export const getCallingCode = (isoCode: string): string | null => {
  return getCountryData(isoCode)?.callingCode || null;
};

export const getCurrency = (isoCode: string): Record<string, any> | null => {
  return getCountryData(isoCode)?.currency || null;
};

export const getLanguages = (isoCode: string): Array<{ name: string; native: string; code: string }> | null => {
  return getCountryData(isoCode)?.languages || null;
};

/**
 * Get emoji flag for country ISO code
 */
export const getEmojiFlag = (isoCode: string): string | null => {
  try {
    const codePoints = isoCode
      .toUpperCase()
      .split('')
      .map((char) => 127397 + char.charCodeAt(0));
    return String.fromCodePoint(...codePoints);
  } catch {
    return null;
  }
};

/**
 * Get emoji unicode for country ISO code
 */
export const getEmojiUnicode = (isoCode: string): string | null => {
  try {
    const codePoints = isoCode
      .toUpperCase()
      .split('')
      .map((char) => 127397 + char.charCodeAt(0));
    return codePoints.map((cp) => `U+${cp.toString(16).toUpperCase()}`).join(' ');
  } catch {
    return null;
  }
};

/**
 * EU country codes
 */
export const EU_COUNTRIES = [
  'AT', 'BE', 'BG', 'HR', 'CY', 'CZ', 'DK', 'EE', 'FI', 'FR', 'DE',
  'GR', 'HU', 'IE', 'IT', 'LV', 'LT', 'LU', 'MT', 'NL', 'PL', 'PT',
  'RO', 'SK', 'SI', 'ES', 'SE',
];

export const isEUCountry = (isoCode: string): boolean => {
  return EU_COUNTRIES.includes(isoCode.toUpperCase());
};

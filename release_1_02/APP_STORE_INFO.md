# Nyndro v1.02 - App Store Submission Info

## 1. Basic Information

| Field | Value |
|-------|-------|
| **App Name** | Nyndro |
| **Version** | 1.02 |
| **Build** | 3 |
| **Bundle ID** | com.marek.piotrowski.nyndro |
| **SKU** | NYNDRO001 |
| **Primary Language** | English (U.S.) |
| **Primary Category** | Lifestyle |
| **Secondary Category** | Health & Fitness |
| **Age Rating** | 4+ |
| **Price** | Free |

---

## 2. Localizations

### Supported Languages

| Language | Locale Code | Name | Subtitle |
|----------|-------------|------|----------|
| English | en-US | Nyndro | Ngöndro Practice Counter |
| Polish | pl | Nyndro | Licznik praktyki Nyndro |
| German | de-DE | Nyndro | Ngöndro Praxis Zähler |

### Metadata Files Location

All localized metadata files are stored in `metadata/` directory:

```
metadata/
├── en-US/
│   ├── name.txt
│   ├── subtitle.txt
│   ├── description.txt
│   ├── keywords.txt
│   └── promotional_text.txt
├── pl/
│   ├── name.txt
│   ├── subtitle.txt
│   ├── description.txt
│   ├── keywords.txt
│   └── promotional_text.txt
└── de-DE/
    ├── name.txt
    ├── subtitle.txt
    ├── description.txt
    ├── keywords.txt
    └── promotional_text.txt
```

---

## 3. Keywords (max 100 characters)

| Language | Keywords | Length |
|----------|----------|--------|
| en-US | buddhism,ngondro,meditation,mantra,counter,practice,mala,prayer,mindfulness,dharma,tibetan | 93 |
| pl | buddyzm,nyndro,medytacja,mantra,licznik,praktyka,mala,modlitwa,uważność,dharma,tybetański | 91 |
| de-DE | buddhismus,ngöndro,meditation,mantra,zähler,praxis,mala,gebet,achtsamkeit,dharma,tibetisch | 92 |

---

## 4. URLs (Required)

| Field | URL | Notes |
|-------|-----|-------|
| **Support URL** | https://github.com/marekpiotrowski/nyndro/issues | Required - update with actual URL |
| **Privacy Policy URL** | https://marekpiotrowski.github.io/nyndro/privacy | Required - see docs/privacy_policy.html |
| **Marketing URL** | (optional) | |

---

## 5. App Review Information

| Field | Value |
|-------|-------|
| **Contact First Name** | Marek |
| **Contact Last Name** | Piotrowski |
| **Contact Phone** | [YOUR PHONE] |
| **Contact Email** | [YOUR EMAIL] |
| **Demo Account Required** | No |
| **Notes for Reviewer** | This is a Buddhist practice tracking app. No account required. Simply add a practice and tap to count repetitions. The app helps practitioners track their progress toward traditional Ngöndro goals (typically 100,000+ repetitions). |

---

## 6. Age Rating Questionnaire

| Question | Answer |
|----------|--------|
| Cartoon or Fantasy Violence | None |
| Realistic Violence | None |
| Sexual Content or Nudity | None |
| Profanity or Crude Humor | None |
| Alcohol, Tobacco, or Drug Use | None |
| Gambling | None |
| Horror/Fear Themes | None |
| Mature/Suggestive Themes | None |
| Medical/Treatment Information | No |
| Unrestricted Web Access | No |

**Result:** 4+ (All Ages)

---

## 7. App Features

### Core Features
- Practice tracking with customizable goals
- Beautiful lotus and mala progress visualizations
- Smart completion predictions
- Practice history and statistics
- Reminders for daily practice
- Data export (JSON, CSV) and import
- Support for English, Polish, and German

### Counter Features
- Configurable count per tap (+1, +21, +108, custom)
- Optional sounds: click, bell, singing bowl, gong
- Haptic feedback (4 levels)
- Keep screen awake option

### Statistics
- Daily, weekly, monthly averages
- Practice streaks tracking
- Completion date predictions
- Activity charts

---

## 8. Technical Information

| Field | Value |
|-------|-------|
| **Minimum iOS Version** | 17.0 |
| **Supported Devices** | iPhone, iPad |
| **Data Storage** | Local (SwiftData) |
| **Network Required** | No |
| **In-App Purchases** | None |
| **Subscriptions** | None |

---

## 9. Screenshots Required

Screenshots are in `screenshots/<locale>/6.7` and `screenshots/<locale>/6.5` (6 per language: onboarding, practices, practice detail, counter, statistics, history).
Regenerate with `./take_screenshots.sh` (iPhone 15 Pro Max simulator, DEBUG demo data).

| Device | Size | Required |
|--------|------|----------|
| iPhone 6.7" | 1290 x 2796 px | Yes |
| iPhone 6.5" | 1242 x 2688 px | Yes (or use 6.7") |
| iPhone 5.5" | 1242 x 2208 px | Optional |

---

## 10. Documents

| Document | Location | Status |
|----------|----------|--------|
| Privacy Policy | `docs/privacy_policy.html` | Ready |
| Support Page | `docs/support.html` | Ready |

---

*Generated for Nyndro v1.02 - November 2026*

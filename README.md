# Mars Rover Photo API
API Version: [![Version](https://img.shields.io/badge/version-1.1.2-brightgreen.svg)](https://github.com/koda-institute/mars-photo-api)
Build status: [![CircleCI](https://dl.circleci.com/status-badge/img/gh/corincerami/mars-photo-api/tree/master.svg?style=svg)](https://dl.circleci.com/status-badge/redirect/gh/corincerami/mars-photo-api/tree/master)

## Introduction
The KODA Mars Rover Photo API (https://rovers.koda.institute/) provides photos from NASA's Mars rovers: new images from Perseverance and Curiosity, and archive images from Opportunity and Spirit. It's designed to make rover photo data accessible to developers, educators, artists, and citizen scientists.

Data is served from https://rovers.koda.institute.

## Quick Start

### How to Step Onto Mars

You don't need a NASA badge to explore Mars. Start by querying the API. All API endpoints are available here:
https://rovers.koda.institute/

```javascript
fetch('https://rovers.koda.institute/api/v1/rovers/curiosity/photos?earth_date=2026-02-15')
  .then(response => response.json())
  .then(data => console.log(data));
```

**Sample response:**

```json
{
  "photos": [
    {
      "id": 91453,
      "sol": 4809,
      "camera": {
        "id": 28,
        "name": "MAHLI",
        "rover_id": 2,
        "full_name": "Mars Hand Lens Imager"
      },
      "img_src": "https://mars.nasa.gov/msl-raw-images/msss/04809/mhli/4809MH0008640011703843C00_DXXX.jpg",
      "earth_date": "2026-02-15",
      "rover": {
        "id": 2,
        "name": "Curiosity",
        "landing_date": "2012-08-06",
        "launch_date": null,
        "status": null,
        "final_sol": null
      }
    }
    // ...more photos
  ]
}
```

*The `rover` object is shortened here. The full response includes about 300 photos from the MAHLI, Mast, FHAZ, RHAZ and NAV cameras for this sol.*

## Rovers

| Rover        | Landed     | Status | Final sol | Photo source |
|--------------|------------|--------|-----------|--------------|
| Perseverance | 2021-02-18 | Active | -         | NASA raw image feed |
| Curiosity    | 2012-08-06 | Active | -         | NASA raw image feed |
| Opportunity  | 2004-01-25 | Mission ended | 5111 (June 2018) | NASA Planetary Data System |
| Spirit       | 2004-01-04 | Mission ended | 2210 (March 2010) | NASA Planetary Data System |

Rover and manifest responses include `final_sol`, the sol of the last contact. It is `null` for active rovers, and ended missions have a `status` of `complete`. `max_sol` is the last sol with photos, which can be earlier than `final_sol`.

## Photo Attributes
Each rover stores photos organized by:
- **sol** – Martian rotation or day since landing
- **earth_date** – Earth calendar date

You can also filter by the camera that took the photo. Each camera has a unique perspective and function.

## Cameras

### Perseverance Rover

| Abbreviation           | Camera Name                       | Type | Color | Purpose |
|------------------------|----------------------------------|------|-------|---------|
| EDL_RUCAM              | Rover Up-Look Camera             | EDL  | ✓ | Captures parachute deployment during landing |
| EDL_RDCAM              | Rover Down-Look Camera           | EDL  | ✓ | Records terrain during descent |
| EDL_DDCAM              | Descent Stage Down-Look Camera   | EDL  | ✓ | Documents landing sequence from descent stage |
| EDL_PUCAM1             | Parachute Up-Look Camera A       | EDL  | ✓ | Monitors parachute during descent |
| EDL_PUCAM2             | Parachute Up-Look Camera B       | EDL  | ✓ | Backup parachute monitoring |
| NAVCAM_LEFT            | Navigation Camera - Left         | Navigation | ✗ | Stereo navigation and path planning (grayscale) |
| NAVCAM_RIGHT           | Navigation Camera - Right        | Navigation | ✗ | Stereo navigation and path planning (grayscale) |
| MCZ_RIGHT              | Mast Camera Zoom - Right         | Science | ✓ | High-resolution color panoramas and geology (zoomable) |
| MCZ_LEFT               | Mast Camera Zoom - Left          | Science | ✓ | High-resolution color panoramas and geology (zoomable) |
| FRONT_HAZCAM_LEFT_A    | Front Hazard Avoidance Camera - Left | Engineering | ✗ | Detects obstacles in rover's path (grayscale) |
| FRONT_HAZCAM_RIGHT_A   | Front Hazard Avoidance Camera - Right | Engineering | ✗ | Detects obstacles in rover's path (grayscale) |
| REAR_HAZCAM_LEFT       | Rear Hazard Avoidance Camera - Left | Engineering | ✗ | Monitors terrain behind rover (grayscale) |
| REAR_HAZCAM_RIGHT      | Rear Hazard Avoidance Camera - Right | Engineering | ✗ | Monitors terrain behind rover (grayscale) |
| SKYCAM                 | MEDA Skycam                      | Atmospheric | ✓ | Color imaging of sky, clouds, and atmospheric conditions |
| SHERLOC_WATSON         | SHERLOC WATSON Camera            | Science | ✓ | Extreme close-up color macro imaging of rock textures |
| SHERLOC_ACI            | SHERLOC Autofocus and Context Imager | Science | ✗ | Close-up context images for SHERLOC measurements (grayscale) |
| SUPERCAM_RMI           | SuperCam Remote Micro Imager     | Science | ✓ | Detailed images of distant targets |
| PIXL_MCC               | PIXL Micro Context Camera        | Science | ✗ | Positions the PIXL instrument on rock targets (grayscale) |
| CACHECAM               | Sample Caching System Camera     | Engineering | ✗ | Inspects collected rock samples (grayscale) |
| LCAM                   | Lander Vision System Camera      | EDL | ✗ | Guides the rover to a safe landing spot (grayscale) |

**Camera Types:**
- **EDL (Entry, Descent, Landing)**: One-time use cameras that documented Perseverance's landing sequence
- **Science**: Primary instruments for geological research and public outreach
- **Navigation**: Autonomous driving and path planning
- **Engineering**: Hazard detection and rover safety
- **Atmospheric**: Weather and sky monitoring

### Curiosity Rover

| Abbreviation | Camera Name                      | Type | Color | Purpose |
|--------------|----------------------------------|------|-------|---------|
| FHAZ         | Front Hazard Avoidance Camera    | Engineering | ✗ | Detects obstacles ahead of rover (grayscale) |
| RHAZ         | Rear Hazard Avoidance Camera     | Engineering | ✗ | Monitors terrain behind rover (grayscale) |
| MAST         | Mast Camera                      | Science | ✓ | High-resolution color panoramas and geology |
| CHEMCAM      | Chemistry and Camera Complex     | Science | ✗ | Remote imaging of laser target spots (grayscale) |
| MAHLI        | Mars Hand Lens Imager            | Science | ✓ | Close-up color images of rocks and soil |
| MARDI        | Mars Descent Imager              | EDL | ✓ | Color images during landing descent |
| NAVCAM       | Navigation Camera                | Navigation | ✗ | Stereo navigation and path planning (grayscale) |

Some of these cameras appear in responses under NASA's more specific names. Filtering by the name above matches all of them, and you can also filter by a specific name.

| Filter  | Also matches |
|---------|--------------|
| FHAZ    | FHAZ_LEFT_A, FHAZ_RIGHT_A, FHAZ_LEFT_B, FHAZ_RIGHT_B |
| RHAZ    | RHAZ_LEFT_A, RHAZ_RIGHT_A, RHAZ_LEFT_B, RHAZ_RIGHT_B |
| NAVCAM  | NAV_LEFT_A, NAV_RIGHT_A, NAV_LEFT_B, NAV_RIGHT_B |
| MAST    | MAST_LEFT, MAST_RIGHT |
| CHEMCAM | CHEMCAM_RMI |

### Opportunity and Spirit Rovers

| Abbreviation | Camera Name                        | Type | Color | Purpose |
|--------------|------------------------------------|------|-------|---------|
| FHAZ         | Front Hazard Avoidance Camera      | Engineering | ✗ | Detects obstacles ahead of rover (grayscale) |
| RHAZ         | Rear Hazard Avoidance Camera       | Engineering | ✗ | Monitors terrain behind rover (grayscale) |
| NAVCAM       | Navigation Camera                  | Navigation | ✗ | Stereo navigation and path planning (grayscale) |
| PANCAM       | Panoramic Camera                   | Science | ✗ | Panoramas, shot through color filters (grayscale) |
| MI           | Microscopic Imager                 | Science | ✗ | Close-ups of rocks and soil (grayscale) |
| ENTRY        | Entry, Descent, and Landing Camera | EDL | ✗ | Landing descent images (grayscale) |

Opportunity and Spirit images are the archive's JPEG previews. Thumbnails are not included.

### Understanding Color vs Grayscale
**Color cameras** (marked with ✓) capture full RGB images ideal for:
- Scientific analysis of rock composition and layering
- Public engagement and education
- Atmospheric and lighting studies
- Detailed geological documentation

**Grayscale cameras** (marked with ✗) are used for:
- Faster image processing and data transmission
- Real-time navigation and hazard detection
- Efficient autonomous driving operations
- Reduced bandwidth requirements

## Querying the API
Base URL: https://rovers.koda.institute/api/v1

### Photos Endpoint

#### By ID
```
GET /photos/<id>
```
Example: https://rovers.koda.institute/api/v1/photos/878

#### By Martian sol:
```
GET /rovers/<rover>/photos?sol=<sol_number>
```
Example: https://rovers.koda.institute/api/v1/rovers/Curiosity/photos?sol=3718

#### By Earth date:
```
GET /rovers/<rover>/photos?earth_date=yyyy-mm-dd
```
Example: https://rovers.koda.institute/api/v1/rovers/Perseverance/photos?earth_date=2025-11-06

#### Filter by camera:
```
GET /rovers/<rover>/photos?sol=<sol_number>&camera=<camera_abbr>
```
Example: https://rovers.koda.institute/api/v1/rovers/perseverance/photos?sol=1676&camera=NAVCAM_LEFT

#### Latest photos:
```
GET /rovers/<rover>/latest_photos
```
Example: https://rovers.koda.institute/api/v1/rovers/Perseverance/latest_photos

### Mission Manifest Endpoint

#### Get mission info:
```
GET /manifests/<rover_name>
```

Response includes:
- name
- landing_date
- max_sol
- max_date
- total_photos
- photos (array of photo objects per sol)

Example: https://rovers.koda.institute/api/v1/manifests/curiosity

## Repository is maintained by KODA
Reach out @ https://koda.institute/  
Find more projects at KODA @ https://koda.institute/

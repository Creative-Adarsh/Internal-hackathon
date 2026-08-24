<p align="center">
  <img src="https://img.shields.io/badge/SANGAM-Reuniting_Families-FF6B35?style=for-the-badge&logoColor=white" alt="Sangam" />
</p>

<h1 align="center">🙏 Sangam — Lost & Found Reunification Platform</h1>

<p align="center">
  <em>AI-powered missing-person matching for mega crowd events like Kumbh Mela, Ganesh Chaturthi processions, and stadium gatherings.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/NestJS-11-E0234E?style=flat-square&logo=nestjs&logoColor=white" />
  <img src="https://img.shields.io/badge/FastAPI-0.141-009688?style=flat-square&logo=fastapi&logoColor=white" />
  <img src="https://img.shields.io/badge/PostgreSQL-Neon-4169E1?style=flat-square&logo=postgresql&logoColor=white" />
  <img src="https://img.shields.io/badge/DeepFace-SFace-FF4081?style=flat-square&logo=tensorflow&logoColor=white" />
  <img src="https://img.shields.io/badge/Prisma-7.x-2D3748?style=flat-square&logo=prisma&logoColor=white" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" />
</p>

---

## 📑 Table of Contents

- [The Problem](#-the-problem)
- [Our Solution](#-our-solution)
- [Key Features](#-key-features)
- [System Architecture](#-system-architecture)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [API Documentation](#-api-documentation)
- [Database Schema](#-database-schema)
- [Multi-Language Support](#-multi-language-support)
- [Team](#-team)
- [Roadmap](#-roadmap)
- [License](#-license)

---

## 🔥 The Problem

> Every year, **thousands of people** — children, elderly, and differently-abled individuals — get separated from their families at India's massive crowd events. Manual coordination between police, volunteers, and help desks is painfully slow, error-prone, and language-fragmented. Precious hours are lost while families panic and victims remain stranded.

---

## 💡 Our Solution

**Sangam** (Sanskrit for "confluence") is a full-stack reunification platform that brings together:

| Pillar | What It Does |
|--------|-------------|
| 📱 **Mobile App** | Lets families pre-register members, file missing/found reports with photos & GPS, and receive real-time match notifications |
| 🖥️ **Backend API** | Manages users, families, reports, lost-and-found centres, and orchestrates the matching pipeline |
| 🤖 **AI Matching Service** | Uses **DeepFace** (SFace model) for face-similarity scoring, combined with location, time, and profile heuristics to rank potential matches |
| 🗄️ **Cloud Database** | Neon-hosted PostgreSQL with geo-indexed tables for lightning-fast spatial queries |

The result: **what used to take hours (or days) now happens in seconds**.

---

## ✨ Key Features

### 👪 Family Management
- Pre-register your family before arriving at the event
- Unique family codes for quick lookup
- Emergency contact info stored centrally

### 📋 Smart Reporting
- File **missing** or **found** person reports in under 60 seconds
- Capture photos directly from the camera or gallery
- Auto-tag GPS coordinates and timestamp
- Clothing description, language spoken, and physical attributes

### 🧠 AI-Powered Face Matching
- DeepFace-based face verification using the **SFace** model
- Cosine-distance similarity scoring (0–100 intuitive scale)
- Automatic match suggestions with confidence breakdown:
  - 📸 Photo similarity score
  - 📍 Location proximity score
  - ⏰ Time-window score
  - 👤 Profile attribute score

### 🔔 Real-Time Notifications
- Push notifications on potential matches
- Status tracking: `missing → potential_match → verified → reunited`
- Full case history audit trail

### 🗺️ Location Intelligence
- Interactive maps powered by **flutter_map** + **OpenStreetMap**
- Geo-indexed queries for nearby reports and lost-and-found centres
- Proximity-based search radius

### 🌐 Multi-Language Support
- 🇬🇧 English
- 🇮🇳 Hindi (हिंदी)
- 🇮🇳 Marathi (मराठी)
- 🇮🇳 Bengali (বাংলা)

### 🔐 Secure Authentication
- JWT-based authentication with Passport.js
- OTP verification via email (Nodemailer)
- Role-based access: `individual` · `family_head` · `lost_found` (staff) · `admin`

---

## 🏗️ System Architecture

```
┌──────────────────────────────────────────────────────────────────────┐
│                          SANGAM PLATFORM                            │
├──────────────────────────────────────────────────────────────────────┤
│                                                                      │
│   ┌──────────────┐     REST API     ┌──────────────────────┐        │
│   │              │ ◄──────────────► │                      │        │
│   │  Flutter App │                  │   NestJS Backend     │        │
│   │  (Mobile)    │                  │   (Port 3000)        │        │
│   │              │                  │                      │        │
│   │  • iOS       │                  │  • Auth (JWT + OTP)  │        │
│   │  • Android   │                  │  • Users & Families  │        │
│   │  • Web       │                  │  • Missing Reports   │        │
│   │              │                  │  • Found Reports     │        │
│   └──────────────┘                  │  • Matches           │        │
│                                     │  • Notifications     │        │
│                                     │  • Centres           │        │
│                                     │  • File Uploads      │        │
│                                     └──────────┬───────────┘        │
│                                                │                     │
│                                     ┌──────────▼───────────┐        │
│   ┌──────────────┐                  │                      │        │
│   │   DeepFace   │ ◄── HTTP ──────► │  PostgreSQL (Neon)   │        │
│   │   Matching   │                  │                      │        │
│   │  (Port 8000) │                  │  • Geo-indexed       │        │
│   │              │                  │  • UUID primary keys  │        │
│   │  • SFace     │                  │  • Status enums      │        │
│   │  • OpenCV    │                  │  • Audit history     │        │
│   │  • FastAPI   │                  └──────────────────────┘        │
│   └──────────────┘                                                   │
│                                                                      │
└──────────────────────────────────────────────────────────────────────┘
```

---

## 🛠️ Tech Stack

### Mobile (Flutter)
| Technology | Purpose |
|-----------|---------|
| Flutter 3.x (Dart) | Cross-platform mobile framework |
| Dio | HTTP client with interceptors |
| flutter_map + latlong2 | Interactive OpenStreetMap maps |
| Geolocator | Device GPS access |
| image_picker | Camera / gallery photo capture |
| Provider | State management |
| shared_preferences | Local token persistence |
| Google Fonts | Typography |
| url_launcher | External link handling |

### Backend (NestJS)
| Technology | Purpose |
|-----------|---------|
| NestJS 11 | TypeScript API framework |
| Prisma 7 | Type-safe ORM with migrations |
| Passport + JWT | Authentication & authorization |
| bcrypt | Password hashing (cost factor 10) |
| Cloudinary | Cloud image storage |
| Multer | Multipart file uploads |
| Nodemailer | Email OTP delivery |
| Swagger (OpenAPI) | Auto-generated API docs |
| class-validator | DTO validation |

### AI Matching Service (FastAPI)
| Technology | Purpose |
|-----------|---------|
| FastAPI | Async Python API server |
| DeepFace | Face verification framework |
| SFace model | Lightweight, accurate face embeddings |
| OpenCV | Image decoding & preprocessing |
| TensorFlow / tf-keras | Neural network runtime |

### Database & Infrastructure
| Technology | Purpose |
|-----------|---------|
| PostgreSQL 16 | Relational database |
| Neon | Serverless Postgres hosting |
| Geo-indexes | Spatial queries on lat/long |
| UUID v4 | Distributed-safe primary keys |

---

## 📁 Project Structure

```
Internal-hackathon/
│
├── 📱 mobile/                      # Flutter mobile application
│   ├── lib/
│   │   ├── main.dart               # App entry point
│   │   ├── app.dart                # MaterialApp configuration
│   │   ├── screens/
│   │   │   ├── sangam_splash.dart  # Animated splash screen
│   │   │   ├── onboarding.dart     # First-time user onboarding
│   │   │   ├── auth_flow.dart      # Login, signup, OTP verification
│   │   │   ├── dashboards.dart     # Role-based home dashboards
│   │   │   ├── report_flow.dart    # Missing/found report wizard
│   │   │   ├── case_details_screen.dart  # Individual case view
│   │   │   ├── profile_flow.dart   # User profile management
│   │   │   └── staff_flow.dart     # Lost-and-found centre staff UI
│   │   ├── services/
│   │   │   ├── api_client.dart     # Centralized HTTP client
│   │   │   ├── auth_service.dart   # Token management
│   │   │   ├── case_service.dart   # Case CRUD operations
│   │   │   ├── report_service.dart # Report submission
│   │   │   ├── face_similarity_service.dart  # AI matching API calls
│   │   │   ├── location_service.dart         # GPS & geocoding
│   │   │   └── profile_services.dart         # Profile API
│   │   ├── models/                 # Data classes
│   │   ├── widgets/                # Reusable UI components
│   │   ├── theme/                  # Design system & theming
│   │   └── localization/           # i18n (EN, HI, MR, BN)
│   ├── assets/                     # App icon, images
│   ├── android/                    # Android platform config
│   ├── ios/                        # iOS platform config
│   └── pubspec.yaml                # Dependencies
│
├── 🖥️ backend/                     # NestJS REST API
│   ├── src/
│   │   ├── main.ts                 # Server bootstrap (port 3000)
│   │   ├── app.module.ts           # Root module
│   │   ├── auth/                   # JWT auth + OTP strategies
│   │   ├── users/                  # User CRUD
│   │   ├── families/               # Family management
│   │   ├── family-members/         # Family member profiles
│   │   ├── missing-reports/        # Missing person reports
│   │   ├── found-reports/          # Found person reports
│   │   ├── matches/                # AI match results
│   │   ├── notifications/          # Push notifications
│   │   ├── centres/                # Lost-and-found centre management
│   │   ├── upload/                 # File upload (Cloudinary)
│   │   └── prisma/                 # Prisma service provider
│   ├── prisma/
│   │   └── schema.prisma           # Database schema (11 models)
│   └── package.json
│
├── 🤖 matching-service/            # Python AI microservice
│   ├── main.py                     # FastAPI app + DeepFace integration
│   ├── compare_local.py            # Local testing utility
│   ├── database/
│   │   ├── 001_init.sql            # Schema creation
│   │   └── 002_indexes.sql         # Performance indexes
│   └── requirements.txt            # Python dependencies
│
└── 📄 README.md                    # ← You are here
```

---

## 🚀 Getting Started

### Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Node.js | ≥ 18.x | [nodejs.org](https://nodejs.org/) |
| Flutter | ≥ 3.11 | [flutter.dev](https://flutter.dev/docs/get-started/install) |
| Python | ≥ 3.10 | [python.org](https://www.python.org/downloads/) |
| PostgreSQL | 16.x (or Neon) | [postgresql.org](https://www.postgresql.org/download/) |

### 1️⃣ Clone the Repository

```bash
git clone https://github.com/Creative-Adarsh/Internal-hackathon.git
cd Internal-hackathon
```

### 2️⃣ Backend Setup

```bash
cd backend

# Install dependencies
npm install

# Configure environment
cp .env.example .env
# Edit .env with your DATABASE_URL, JWT_SECRET, CLOUDINARY_*, SMTP_* values

# Generate Prisma client
npx prisma generate

# Run database migrations
npx prisma db push

# Start development server
npm run start:dev
# ✅ API running at http://localhost:3000
```

### 3️⃣ AI Matching Service Setup

```bash
cd matching-service

# Create virtual environment
python -m venv venv
venv\Scripts\activate        # Windows
# source venv/bin/activate   # macOS / Linux

# Install dependencies
pip install -r requirements.txt

# Start the service
uvicorn main:app --host 127.0.0.1 --port 8000 --reload
# ✅ Face similarity API at http://localhost:8000
# 📖 Swagger docs at http://localhost:8000/docs
```

### 4️⃣ Mobile App Setup

```bash
cd mobile

# Get Flutter packages
flutter pub get

# Run on connected device / emulator
flutter run

# For Android via USB (connect backend through ADB):
adb reverse tcp:3000 tcp:3000
adb reverse tcp:8000 tcp:8000
```

---

## 📖 API Documentation

Once the backend is running, interactive Swagger documentation is available at:

```
http://localhost:3000/api
```

### Core Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/auth/register` | Register a new user |
| `POST` | `/auth/login` | Login & receive JWT |
| `POST` | `/auth/send-otp` | Send OTP to email |
| `POST` | `/auth/verify-otp` | Verify OTP code |
| | | |
| `GET` | `/users/me` | Get current user profile |
| `PATCH` | `/users/me` | Update profile |
| | | |
| `POST` | `/families` | Create a family group |
| `GET` | `/families/:id` | Get family details |
| `POST` | `/family-members` | Add family member |
| | | |
| `POST` | `/missing-reports` | File a missing person report |
| `GET` | `/missing-reports` | List missing reports |
| `POST` | `/found-reports` | File a found person report |
| `GET` | `/found-reports` | List found reports |
| | | |
| `GET` | `/matches` | Get AI-generated matches |
| `PATCH` | `/matches/:id` | Verify / reject a match |
| | | |
| `POST` | `/compare` | Face similarity comparison (AI service) |
| `GET` | `/health` | AI service health check |

---

## 🗃️ Database Schema

The platform uses **11 interconnected models** with full referential integrity:

```
┌─────────┐       ┌──────────────┐       ┌─────────────────┐
│  users  │──1:N──│   families   │──1:N──│ family_members  │
└────┬────┘       └──────────────┘       └───────┬─────────┘
     │                                           │
     │ 1:N                                       │ 1:N
     ▼                                           ▼
┌────────────────┐                     ┌─────────────────┐
│ found_reports  │──────N:M───────────►│ missing_reports  │
└───────┬────────┘    (matches)        └─────────────────┘
        │                ▲
        │           ┌────┴─────┐
        └──────────►│ matches  │──1:N──► notifications
                    └──────────┘

  + otp_codes              (authentication)
  + lost_found_centres     (physical help desks)
  + case_status_history    (audit trail)
```

### Key Design Decisions
- **UUID v4** primary keys — safe for distributed inserts across mobile devices
- **Geo-indexes** on `(latitude, longitude)` — sub-millisecond spatial queries
- **Enum-driven status machines** — compile-time safety for case lifecycle
- **Cascading deletes** — referential integrity on family member removal
- **Timestamptz** — timezone-aware audit trails across Indian states

---

## 🌍 Multi-Language Support

Sangam supports **4 languages** out of the box, with a complete translation file covering 1,500+ UI strings:

| Language | Locale Code | Coverage |
|----------|-------------|----------|
| 🇬🇧 English | `en` | ✅ 100% |
| 🇮🇳 Hindi | `hi` | ✅ 100% |
| 🇮🇳 Marathi | `mr` | ✅ 100% |
| 🇮🇳 Bengali | `bn` | ✅ 100% |

Users can switch languages at any time from the app settings. The entire UI — including form labels, error messages, notifications, and help text — is fully localized.

---

## 👥 Team

Built with ❤️ during the **Internal Hackathon** by:

| Member | Role |
|--------|------|
| **Adarsh** | Team Lead · Full-Stack Development · System Architecture |
| **Aman** | Backend Development · Database Design |
| **Piyush** | Mobile Development · UI/UX |
| **Akshit** | Mobile Development · Features |
| **Esha** | Design · Testing |
| **Sneha** | Research · Documentation |

---

## 🗺️ Roadmap

- [x] Core missing/found report flow
- [x] AI face-similarity matching (DeepFace + SFace)
- [x] Family pre-registration system
- [x] Multi-language support (EN, HI, MR, BN)
- [x] Role-based dashboards (Individual, Family Head, Staff, Admin)
- [x] Lost-and-found centre management
- [x] OTP-based authentication
- [ ] Push notifications via Firebase Cloud Messaging
- [ ] Offline-first mode with local SQLite sync
- [ ] Voice-based report filing for illiterate users
- [ ] Integration with government missing-person databases
- [ ] Real-time WebSocket updates
- [ ] Analytics dashboard for event administrators
- [ ] SMS fallback for feature phones

---

## 📄 License

This project is licensed under the **MIT License** — see below for details.

```
MIT License

Copyright (c) 2026 Team Sangam (Creative-Adarsh)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

### Third-Party Licenses

This project relies on the following open-source software:

| Dependency | License | Usage |
|-----------|---------|-------|
| [Flutter](https://flutter.dev/) | BSD-3-Clause | Mobile framework |
| [NestJS](https://nestjs.com/) | MIT | Backend framework |
| [FastAPI](https://fastapi.tiangolo.com/) | MIT | AI microservice framework |
| [Prisma](https://www.prisma.io/) | Apache-2.0 | Database ORM |
| [DeepFace](https://github.com/serengil/deepface) | MIT | Face verification |
| [OpenCV](https://opencv.org/) | Apache-2.0 | Image processing |
| [TensorFlow](https://www.tensorflow.org/) | Apache-2.0 | ML runtime |
| [PostgreSQL](https://www.postgresql.org/) | PostgreSQL License | Database |
| [Cloudinary](https://cloudinary.com/) | Proprietary (free tier) | Image hosting |

---

<p align="center">
  <strong>🙏 Sangam — Because every reunion matters.</strong>
</p>

<p align="center">
  <sub>Built at Internal Hackathon 2026 · Made in India 🇮🇳</sub>
</p>
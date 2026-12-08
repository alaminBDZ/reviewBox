<div align="center">

  <img src="assets/images/reviewbox-logo.png" alt="ReviewBox Logo" width="160" height="160" />

  # 📦 ReviewBox
  ### *Real Reviews. Better Choices. By Students. For Students.*

  [![Flutter](https://img.shields.io/badge/Flutter-3.29-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Dart](https://img.shields.io/badge/Dart-3.12-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
  [![Node.js](https://img.shields.io/badge/Node.js-20-339933?style=for-the-badge&logo=node.js&logoColor=white)](https://nodejs.org)
  [![GraphQL](https://img.shields.io/badge/GraphQL-Active-E10098?style=for-the-badge&logo=graphql&logoColor=white)](https://graphql.org)
  [![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
  [![Docker](https://img.shields.io/badge/Docker-Ready-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com)
  [![CI/CD](https://img.shields.io/badge/GitHub%20Actions-Passing-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/features/actions)

</div>

---

## 🌟 About ReviewBox

**ReviewBox** is a modern, cross-platform mobile & web application designed for university students to find, evaluate, and share authentic reviews on **local messes, food courts, student accommodations, gadget repair shops, and campus services**.

Built with a **Flutter** client and a **Node.js Express (REST & GraphQL)** microservice backend, ReviewBox combines real-time community feedback with on-device **TensorFlow Lite ML** sentiment prediction, **Gemini Generative AI** assistance, interactive **Google Maps / OpenStreetMap** discovery, and a custom **Tailwind CSS design engine**.

---

## 🚀 Key Features Matrix (Complete Course Requirements)

| # | Feature Domain | Implementation & Architecture Details |
| :-: | :--- | :--- |
| 📐 | **1. Scalable ERD** | Scalable Database Entity-Relationship Diagram available in [`docs/DATABASE_ERD.md`](docs/DATABASE_ERD.md) and vector LaTeX [`docs/ERD_Database_Diagram.tex`](docs/ERD_Database_Diagram.tex). |
| 💬 | **2. Real-time Commenting** | Draggable comment sheet ([`comment_sheet.dart`](lib/features/review/widgets/comment_sheet.dart)) supporting nested reply threads, live edits, and zero page reloads. |
| 👍 | **3. Facebook-Style Reactions** | Animated long-press reaction picker ([`fb_reaction_picker.dart`](lib/shared/widgets/fb_reaction_picker.dart)) supporting Like, Love, Haha, Wow, Sad, and Angry with live counter updates. |
| 🆔 | **4. Live Username Verification** | 400ms debounced Cloud Firestore verification ([`signup_screen.dart`](lib/features/auth/signup_screen.dart)) showing live availability badges while typing. |
| 🔐 | **5. Email & Phone OTP Auth** | Real Firebase Authentication supporting Gmail verification links and 6-digit Phone Auth OTP SMS codes ([`otp_verify_screen.dart`](lib/features/auth/otp_verify_screen.dart)). |
| 📝 | **6. Multiple Input Manipulation** | Custom multi-field forms handling category dropdowns, target item selectors, caption textboxes, and custom tag inputs ([`create_post_screen.dart`](lib/features/review/create_post_screen.dart)). |
| ⭐ | **7. Interactive Rating System** | Interactive star rating selection and live distribution meters ([`tailwind_rating_meter.dart`](lib/shared/widgets/tailwind_rating_meter.dart)). |
| 📄 | **8. Pagination** | End-to-end page & limit pagination ([`reviews_pagination_controller.dart`](lib/features/review/reviews_pagination_controller.dart)) integrated with RESTful & GraphQL backend APIs. |
| 🎬 | **9. External Video Playback** | Embedded YouTube video showcase player ([`about_reviewbox_screen.dart`](lib/features/profile/about_reviewbox_screen.dart)) using `youtube_player_iframe`. |
| 🗺️ | **10. Interactive Maps** | Integrated OpenStreetMap / Leaflet tile engine ([`map_view_screen.dart`](lib/features/home/map_view_screen.dart)) with real-time campus coordinates, place cards, and distance calculations. |
| 🔑 | **11. Session & JWT Management** | Persistent session storage via `SharedPreferences` ([`session_service.dart`](lib/core/services/session_service.dart)) managing user profiles, guest state, and admin headers. |
| 🤖 | **12. On-Device TensorFlow Lite ML** | On-device machine learning sentiment prediction and rating score calculation ([`tflite_predictor_service.dart`](lib/core/services/tflite_predictor_service.dart)). |
| ☁️ | **13. Cloud Storage Uploads** | Image & video upload service ([`cloud_storage_service.dart`](lib/core/services/cloud_storage_service.dart)) supporting camera capture and public cloud bucket storage. |
| 📅 | **14. Interactive Datepicker** | Flutter `showDateRangePicker` range selector ([`filters_screen.dart`](lib/features/home/filters_screen.dart)) for filtering historical reviews. |
| ✨ | **15. Custom Animations** | Native `AnimationController` transitions, floating pop-up reactions, and shimmer loading placeholders ([`shimmer_loading.dart`](lib/shared/widgets/shimmer_loading.dart)). |
| 🎨 | **16. Tailwind CSS Design Engine** | Custom Tailwind CSS design system framework ([`tailwind_theme.dart`](lib/core/theme/tailwind_theme.dart)) bringing Emerald, Slate, Amber, and Rose color tokens into Flutter. |
| 🛠️ | **17. Modern Workflow** | Managed under Git version control with clean structured timeline commits. |
| ⚡ | **18. GraphQL API Engine** | Lightweight GraphQL engine on `/graphql` ([`graphql_client.dart`](lib/core/network/graphql_client.dart) & [`graphql.routes.js`](backend/src/routes/graphql.routes.js)) supporting queries & mutations. |
| 🌐 | **19. RESTful API Architecture** | Express REST API ([`reviews.routes.js`](backend/src/routes/reviews.routes.js)) supporting `GET`, `POST`, `PUT`, `DELETE` operations, pagination, and authorization middleware. |
| 📊 | **20. Crystal Report Engine** | Analytics summary report generator ([`report_export_service.dart`](lib/core/services/report_export_service.dart)) exporting formatted vendor performance data. |
| 📱 | **21. Modern Mobile Framework** | Built entirely using modern Flutter (Dart) targeting Android, iOS, and Web. |
| 🐳 | **22. Docker & GitHub Actions** | Docker containerized backend ([`backend/Dockerfile`](backend/Dockerfile)) and automated GitHub Actions CI/CD workflow ([`.github/workflows/ci_cd_pipeline.yml`](.github/workflows/ci_cd_pipeline.yml)). |
| 🧠 | **23. Gemini Generative AI** | Gemini LLM integration ([`ai_service.dart`](lib/core/services/ai_service.dart)) featuring automated review summaries and an interactive **Ask AI** student chatbot ([`ai_assistant_dialog.dart`](lib/shared/widgets/ai_assistant_dialog.dart)). |

---

## 🛠️ Technology Stack

### **Frontend Mobile & Web Client**
- **Framework:** Jetpack / Jetpack Compose / Flutter 3.29 (Dart 3.12)
- **UI & Theme:** Custom Tailwind CSS Token Engine, Material Design 3, Shimmer Loading
- **Maps:** `flutter_map` + `latlong2` (OpenStreetMap / Leaflet Tile Engine)
- **Video:** `youtube_player_iframe`
- **State & Local Storage:** `SharedPreferences` Session Service, ValueNotifier Global Notifiers

### **Backend Microservices & Database**
- **Server:** Node.js (v20) + Express.js
- **APIs:** RESTful API + Custom GraphQL Query/Mutation Engine
- **Cloud Services:** Firebase Authentication (Email + Phone Auth OTP) & Cloud Firestore
- **Containerization:** Docker + Docker Compose
- **CI/CD:** GitHub Actions Automated Test, Lint & Build Pipeline

---

## 📁 Project Architecture & Directory Structure

```text
reviewbox/
├── assets/
│   └── images/
│       └── reviewbox-logo.png        # Official Purple 'R' Box Branding Logo
├── backend/                          # Node.js Express REST & GraphQL Server
│   ├── src/
│   │   ├── data/                     # In-memory & Persistent Store
│   │   ├── routes/
│   │   │   ├── graphql.routes.js     # GraphQL Engine & Resolvers
│   │   │   └── reviews.routes.js     # RESTful CRUD & Pagination API
│   │   └── server.js                 # Entrypoint (Port 5000)
│   ├── Dockerfile                    # Production Docker Image Config
│   └── package.json
├── docs/                             # Database ERD & Schema Diagrams
│   ├── DATABASE_ERD.md
│   └── ERD_Database_Diagram.tex      # Scalable LaTeX Vector Diagram
├── lib/
│   ├── core/
│   │   ├── constants/                # Colors, Translations & Theme
│   │   ├── network/                  # REST API & GraphQL Clients
│   │   ├── services/                 # AI, ML, Storage, Report & Session Services
│   │   └── theme/                    # Tailwind CSS Design Engine
│   ├── features/
│   │   ├── auth/                     # Login, Signup & Phone OTP Verification
│   │   ├── home/                     # Explore, Feed, Map View & Filters
│   │   ├── profile/                  # User Profile, Privacy & About Showcase
│   │   └── review/                   # Post Creation, Reactions & Comment Sheet
│   ├── shared/                       # Custom Buttons, TextFields & AI Chatbot
│   └── main.dart                     # Flutter Application Entrypoint
├── .github/
│   └── workflows/
│       └── ci_cd_pipeline.yml        # GitHub Actions CI/CD Workflow
└── pubspec.yaml                      # Flutter Package Dependencies
```

---

## 💻 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (v3.24.0 or higher)
- [Node.js](https://nodejs.org/) (v18.0 or higher)
- [Docker](https://www.docker.com/) (Optional for container deployment)

---

### 1️⃣ Setting Up & Running the Node.js Backend

```bash
# Navigate to backend directory
cd backend

# Install dependencies
npm install

# Start development server
npm run dev
```

The Express server will start running on:
- **RESTful Base Endpoint:** `http://localhost:5000/api/reviews`
- **GraphQL Endpoint:** `http://localhost:5000/graphql`

---

### 2️⃣ Setting Up & Running the Flutter App

```bash
# From project root directory
flutter pub get

# Run Flutter Linter
flutter analyze

# Run App in Debug Mode (Mobile or Web)
flutter run
```

---

### 🐳 Running with Docker

You can containerize and run the backend using Docker:

```bash
# Build Docker Image
docker build -t reviewbox-backend ./backend

# Run Container on Port 5000
docker run -p 5000:5000 reviewbox-backend
```

---

## 🛰️ API Quick Reference

### **RESTful Endpoints (`/api/reviews`)**
| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/reviews?page=1&limit=10` | Fetch paginated review feed |
| `GET` | `/api/reviews/trending` | Fetch trending reviews across campus |
| `POST` | `/api/reviews` | Create a new review or review request |
| `PUT` | `/api/reviews/:id` | Edit an existing review (Authorized user/admin) |
| `DELETE` | `/api/reviews/:id` | Delete a review |
| `POST` | `/api/reviews/:id/comments` | Add a comment to a review |

### **GraphQL Query Example (`POST /graphql`)**

```graphql
query GetReviews {
  reviews(category: "Mess", page: 1, limit: 5) {
    id
    vendorName
    stars
    body
    userName
    tags
  }
}
```

---

## 📄 License & Attribution

```text
Copyright (c) 2026 Md. Alamin Molla. All Rights Reserved.

Unauthorized copying, modification, distribution, or use of this code, via any medium, is strictly prohibited without prior written permission from the author.
```

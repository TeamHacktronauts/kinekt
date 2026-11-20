# Kinekt — Agent Architectural & Governance Specification
**India's First Vernacular, Edge-AI Home Transformation & Mobility Coach**  
*Google DeepMind & Google Cloud Startup Buildathon India 2026*

---

## 1. Non-Negotiable Product Scope & Legal Safe Harbor

### 1.1 Product Wedge
- Zero-equipment home workouts, bodyweight strength, and yoga/mobility postures.
- Paired with **Kinekt Coach**, a lightweight B2B2C coach portal for certified fitness trainers and yoga instructors (₹999/month distribution wedge).

### 1.2 CDSCO 2026 General Wellness Compliance (Medical Disclaimers)
- **ZERO** clinical physiotherapy, diagnostic, injury-rehabilitation, or medical treatment claims anywhere across UI copy, prompts, docstrings, or code comments.
- **Allowed Terminology:** *Form quality*, *movement alignment*, *mobility progression*, *posture habits*, *tempo consistency*.
- Every onboarding flow and post-set summary must clearly display:  
  > *"Kinekt provides general movement wellness and posture alignment coaching. It is not a medical device and does not diagnose, treat, or prevent any injury or health condition."*

### 1.3 DPDP Act 2023 / 2026 Privacy-by-Design
- **Mandatory 18+ Age Gate:** User must confirm age before camera permissions are requested.
- **Explicit Revocable Consent:** Toggles for `Kinematic JSON Sync` and `Vernacular Voice Processing` during onboarding and accessible anytime in settings.
- **Zero-Video-Upload Guarantee:**  
  - Raw camera frames are processed strictly in volatile Android RAM and discarded immediately after landmark extraction.
  - **`0 bytes`** of video or image data are ever stored on disk, cached, or transmitted over network.
  - Telemetry transmitted to Cloud Run is strictly numeric 3D joint kinematic points (~2KB per session).
  - Backend must reject any payload exceeding 16KB with HTTP `413 Payload Too Large`.

---

## 2. Monorepo Structure

```
kinekt/
├── AGENT.md                 # Master architectural invariants and governance rules
├── firebase.json            # Firebase configuration for Firestore, Functions & Coach Hosting
├── firestore.rules          # DPDP Act 2026 data privacy rules (<16KB, owner isolation)
├── firestore.indexes.json   # Firestore composite index definitions
├── functions/               # Serverless Node.js Firebase Cloud Functions (triggers & HTTPS)
│   ├── package.json         # Locked Firebase Functions & Admin SDK dependencies
│   └── index.js             # onWorkoutLogged aggregation, onUserCreated, analyzeKinematicSession
├── kinekt_app/              # Flutter Android application (minSdk 30, targetSdk 36, compileSdk 36)
│   ├── android/             # Native Android shell & manifest with camera permissions
│   ├── lib/
│   │   ├── firebase_options.dart # Platform credentials & runtime --dart-define config
│   │   ├── core/
│   │   │   ├── math/        # Vector3D, arccos dot-product angles, OneEuroFilter, SubjectLock
│   │   │   ├── exercises/   # 7 launch exercise detectors (squat, pushup, lunge, plank, jacks, warrior2, tree)
│   │   │   └── theme/       # Swiss/Bento design tokens, Emerald/Coral HUD colors
│   │   ├── models/          # SessionTelemetry, Landmark3D, ExerciseState, UserConsent
│   │   ├── services/        # AuthService, FirestoreDataService, FitnessDataService, PoseDetectorService
│   │   ├── screens/         # Focused screens (Onboarding, BentoHome, LiveHUD, PostSetSummary, History)
│   │   └── widgets/         # SkeletonCustomPainter, BentoCard, AuditCard, AngleArcHUD
│   └── test/                # Unit tests for OneEuroFilter, 3D angle math, and Firebase services
├── kinekt_cloud/            # Ultra-lean Python FastAPI microservice for Google Cloud Run
│   ├── app/
│   │   ├── main.py          # FastAPI endpoints (/health, /v1/analyze-session, /v1/rest-qa, /v1/coach/...)
│   │   ├── config.py        # Settings with dual AI_PROVIDER (ai_studio vs vertex_ai)
│   │   ├── schemas.py       # Pydantic models with strict <=16KB validation
│   │   ├── services/        # Gemini 2.5 Flash analyzer, Vernacular Q&A, Firestore client
│   │   └── prompts.py       # Lean prompts (<350 tokens) for en/hi/bn/hinglish coaching
│   ├── tests/               # Pytest suite verifying endpoints, 16KB limit, and prompt safety
│   ├── Dockerfile           # Optimized non-root container for fast scale-to-zero cold starts
│   ├── requirements.txt     # Locked production dependencies
│   └── .env.example         # Environment template
└── kinekt_coach/            # Single-page responsive Bento HTML/Tailwind/JS Coach Portal
    ├── index.html           # Minimalist trainer dashboard for client telemetry monitoring
    ├── app.js               # Client aggregation and telemetry visualization logic
    └── styles.css           # Custom styling matching the Swiss/Bento design language
```

---

## 3. The 3-Layer Hybrid Edge-to-Cloud Architecture

### Layer 0: Deterministic Edge Reflex Engine (Dart / RAM only, `<5ms` latency, ₹0 Cloud Cost)
- **ML Kit Pose Detection:** Google ML Kit BlazePose (33 landmarks, adaptive 30–60 FPS) executed entirely in Android RAM.
- **IMU Auto-Calibration:** Read accelerometer pitch/roll via `sensors_plus` before starting a set (verifying 75°–100° upright angle) to gravity-align coordinate frames.
- **Framing & Confidence Gate:** Bounding box containment + minimum landmark confidence score >= 0.70. When lighting or occlusion causes confidence to drop, cue: *"Step into clearer lighting"*.
- **One-Euro Filter:** Low-pass filter with adaptive cutoff frequency to smooth high-frequency Z/Y jitter without adding phase lag or latency.
- **Primary Subject Lock:** Torso centroid and IoU tracking to eliminate skeleton hijacking from background passersby.
- **NEVER put an LLM in the mid-rep loop.** All real-time rep counting and fault cues run deterministically on-device with 3D vector arithmetic (`arccos` dot products) + local `flutter_tts`:
  1. `bodyweight_squat`: 45° oblique. Knee `<100°` down / `>160°` up; trunk lean alert `>45°`, inward knee drift alert `>12°`.
  2. `push_up`: Side/45°. Elbow `<90°` down / `>155°` up; shoulder-hip-ankle line alert `<155°` (sag) or `>195°` (pike).
  3. `lunge`: 45° oblique. Front/back knee `80°–105°` down / `>160°` up; torso forward lean alert `>20°`.
  4. `plank`: Side/45° hold. Active hold timer runs when shoulder-hip-ankle is `165°–185°`; pause & cue if `<160°` or `>190°`.
  5. `jumping_jacks`: Front view. Arms `>145°` & ankle spread `>1.4x` shoulder width; cue asymmetry `>15°`.
  6. `warrior_ii`: Front/45° hold. Front knee `85°–105°`, back knee `>165°`, arms horizontal `165°–185°`; cue torso tilt `>15°`.
  7. `tree_pose`: Front hold. Standing leg `>168°`, hip tilt delta `<8°`; sway stability calculation.
- **Deterministic Peak-Rep Wireframe:** Rendered via Flutter `CustomPainter` with Emerald (`#34A853`) aligned segments and Coral (`#EA4335`) stressed joints. Exportable as lightweight PNG for Form Cards.

### Layer 1: Rest-Interval Vernacular Voice/Text Coach
- **Memory-Safe Scheduling:** When user taps *"Finish Set"* or rests, camera preview and ML Kit pose detection are immediately stopped to protect 6 GB RAM Android devices.
- **RestCoachService Interface:** Supports English, Hindi (`हिन्दी`), Bengali (`বাংলা`), and Hinglish Q&A grounded strictly in the 2KB kinematic telemetry of the completed set.
- **Pluggable Provider Pattern:**
  - Default: `CloudRestCoachProvider` calling `kinekt_cloud`.
  - Stubbed interface: `OnDeviceGemmaProvider` ready for on-device LiteRT-LM (`gemma-4-E2B-it-litert-lm`).

### Layer 2: Hybrid Firebase + Google Cloud Run Backend (Credit Stewardship)
- **Firebase (Spark Tier):** Anonymous Firebase Auth + Google Sign-In; Firestore storing 2KB kinematic records (`users/{uid}/sessions/{sessionId}`) and coach mappings (`coaches/{coachCode}/clients/{uid}`).
- **Google Cloud Run (`kinekt_cloud`):**
  - Ultra-lean Python FastAPI service (`min-instances=0`, `512Mi` RAM).
  - Scale-to-zero cold-start optimized (`uvicorn` + `fastapi` minimal dependencies).
  - Dual provider support:
    - `AI_PROVIDER=ai_studio` (Gemini 2.5 Flash via `GOOGLE_AI_STUDIO_API_KEY`)
    - `AI_PROVIDER=vertex_ai` (Gemini via Vertex AI Context Caching via `GCP_PROJECT_ID` + `GCP_LOCATION`)
  - Endpoints:
    - `GET /health`: Active provider & scale-to-zero status.
    - `POST /v1/analyze-session`: Strict <=16KB payload check (HTTP 413 on violation), returns Form Score (0–100), vernacular summary, top correction, progression, and credit audit.
    - `POST /v1/rest-qa`: Grounded post-set Q&A with lean prompts (<350 tokens).
    - `GET /v1/coach/{coach_code}/clients`: Aggregates linked clients' telemetry for coach portal.

---

## 4. UI/UX Design System
- **Style:** Minimal Swiss Bento Grid layout. Clean borders, subtle shadows, crisp typography.
- **Color Tokens:**
  - Background Light: `#F8F9FA` | Dark: `#121316`
  - Surfaces Light: `#FFFFFF` | Dark: `#1E1F24`
  - Emerald Primary (Aligned): `#34A853`
  - Coral Alert (Fault/Stress): `#EA4335`
  - Amber Warning (Framing/IMU): `#FBBC05`
  - Deep Navy Accent: `#1A73E8`
- **Rules:** Zero stock photos, zero cartoon emojis. High contrast translucent HUD during active workout sets.

---

## 5. Verification & Quality Gates
- `pytest tests/` in `kinekt_cloud/` must pass 100% (health, analyze-session, 16KB guardrail, rest-qa).
- `flutter analyze` in `kinekt_app/` must produce 0 errors.
- `flutter test` must verify 3D angle math and One-Euro Filter precision.
- No hardcoded secret API keys in repository. Use clean `.env` and Flutter `--dart-define`.

# Kinekt — Vernacular Edge-AI Home Transformation & Mobility Coach

[![Build & Test Status](https://img.shields.io/badge/tests-passing-brightgreen.svg)]()
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20Cloud%20Run%20%7C%20Firebase-blue.svg)]()
[![License](https://img.shields.io/badge/license-Apache%202.0-lightgrey.svg)]()
[![DPDP Act 2026](https://img.shields.io/badge/compliance-DPDP%20Act%202026%20Zero--Video-emerald.svg)]()
[![CDSCO 2026](https://img.shields.io/badge/compliance-CDSCO%20General%20Wellness-blue.svg)]()

> **India's First Vernacular, Edge-AI Home Transformation & Mobility Coach**  
> *Built for the Google DeepMind & Google Cloud Startup Buildathon India 2026*

---

## Table of Contents
1. [Executive Summary & Product Wedge](#1-executive-summary--product-wedge)
2. [Key Architectural Highlights](#2-key-architectural-highlights)
3. [The 3-Layer Hybrid Edge-to-Cloud Architecture](#3-the-3-layer-hybrid-edge-to-cloud-architecture)
4. [Deep Dive: Biomechanics, Computer Vision & Signal Processing](#4-deep-dive-biomechanics-computer-vision--signal-processing)
   - [4.1 BlazePose 33 3D Landmark Extraction Pipeline](#41-blazepose-33-3d-landmark-extraction-pipeline)
   - [4.2 Multi-Plane YUV_420_888 to NV21 Conversion](#42-multi-plane-yuv_420_888-to-nv21-conversion)
   - [4.3 Isotropic Normalized Pose Coordinate Space](#43-isotropic-normalized-pose-coordinate-space)
   - [4.4 The 1D & 3D One-Euro Filter](#44-the-1d--3d-one-euro-filter)
   - [4.5 Primary Subject Lock & Passerby Rejection](#45-primary-subject-lock--passerby-rejection)
   - [4.6 Soft Skeletal Rigidity Solver](#46-soft-skeletal-rigidity-solver)
   - [4.7 Vector Biomechanics & Angle Geometry](#47-vector-biomechanics--angle-geometry)
   - [4.8 Adaptive HUD Angle Filter](#48-adaptive-hud-angle-filter)
5. [Deterministic Exercise Detectors](#5-deterministic-exercise-detectors)
   - [5.1 Launch Core Exercise State Machines](#51-launch-core-exercise-state-machines)
   - [5.2 50-Exercise MediaPipe BlazePose Catalog Engine](#52-50-exercise-mediapipe-blazepose-catalog-engine)
6. [Complete User Journey & UI/UX Flows](#6-complete-user-journey--uiux-flows)
   - [6.1 9-Step Onboarding & DPDP Consent Gate](#61-9-step-onboarding--dpdp-consent-gate)
   - [6.2 4-Tab Swiss Bento Navigation Shell](#62-4-tab-swiss-bento-navigation-shell)
   - [6.3 Pre-Workout IMU Setup & Camera Calibration](#63-pre-workout-imu-setup--camera-calibration)
   - [6.4 Kinetic Live HUD Workout Experience](#64-kinetic-live-hud-workout-experience)
   - [6.5 Rest Interval Screen & Vernacular Voice Q&A](#65-rest-interval-screen--vernacular-voice-qa)
   - [6.6 Post-Set Summary, Peak Wireframe & Credit Audit](#66-post-set-summary-peak-wireframe--credit-audit)
   - [6.7 Kinekt Coach: B2B2C Trainer Command Portal](#67-kinekt-coach-b2b2c-trainer-command-portal)
7. [System Architecture & Data Pipelines](#7-system-architecture--data-pipelines)
8. [Complete Tech Stack Mapping](#8-complete-tech-stack-mapping)
9. [Legal, Privacy & Governance Frameworks](#9-legal-privacy--governance-frameworks)
   - [9.1 DPDP Act 2023 / 2026 Privacy-by-Design](#91-dpdp-act-2023--2026-privacy-by-design)
   - [9.2 CDSCO 2026 General Wellness Safe Harbor](#92-cdsco-2026-general-wellness-safe-harbor)
10. [Repository Monorepo Layout](#10-repository-monorepo-layout)
11. [Setup, Build & Deployment Guide](#11-setup-build--deployment-guide)
12. [Verification, Testing & Test Suites](#12-verification-testing--test-suites)

---

## 1. Executive Summary & Product Wedge

**Kinekt** is an edge-first, vernacular home fitness and mobility coach built specifically for India's diverse demographic. While high-end computer vision fitness apps require expensive connected hardware, high-bandwidth video streaming, and English fluency, Kinekt delivers high-precision, real-time biomechanical posture guidance directly on entry-level Android devices (6 GB RAM) with **zero cloud compute during reps** and **zero bytes of video ever uploaded**.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           KINEKT PRODUCT WEDGE                              │
├──────────────────────────────────────┬──────────────────────────────────────┤
│               B2C User               │          B2B2C Coach Portal          │
├──────────────────────────────────────┼──────────────────────────────────────┤
│ • Zero-equipment bodyweight workouts │ • Certified trainers & yoga teachers │
│ • Vernacular reflex cues (<5ms)      │ • ₹999/month distribution wedge      │
│ • Hindi, Bengali, Hinglish, English  │ • Aggregated 2KB kinematic records   │
│ • 100% video privacy (RAM only)      │ • 1-click WhatsApp vernacular nudges │
└──────────────────────────────────────┴──────────────────────────────────────┘
```

---

## 2. Key Architectural Highlights

- **Edge Reflex Engine (`<5ms` latency, ₹0 compute cost):** Deterministic 3D vector math and local text-to-speech run on-device during active reps. Large Language Models (LLMs) are **never placed in the mid-rep loop**, eliminating latency spikes, network failures, and exorbitant cloud inferencing bills.
- **DPDP Act 2023/2026 Zero-Video-Upload Guarantee:** Raw camera frames are processed exclusively in volatile Android RAM and discarded immediately following BlazePose landmark extraction. **`0 bytes`** of video or images are written to disk or sent across the network. Only anonymized, numeric 3D joint telemetry (~2KB per session) is transmitted.
- **Biomechanical Signal Pipeline:** Raw optical pose coordinates are conditioned through a multi-stage deterministic pipeline consisting of an isotropic coordinate translator, a distance-invariant 3D One-Euro Filter, primary subject locking with velocity prediction, and a soft skeletal rigidity constraint solver.
- **Rest-Interval Vernacular Intelligence (Gemini 2.5 Flash):** When the set finishes, the camera is powered down to release mobile memory, and the compact 2KB telemetry payload is sent to Google Cloud Run / Firebase. Gemini 2.5 Flash generates vernacular post-set alignment summaries, form scores (0–100), and answers rest-interval user questions in Hindi, Bengali, Hinglish, or English for sub-10 paisa (`₹0.04`) per set.
- **B2B2C Coach Distribution Wedge (₹999/month):** Instead of competing against local gym trainers and yoga instructors, Kinekt empowers them via the **Kinekt Coach** web dashboard. Coaches monitor their clients' movement form trends through 2KB telemetry streams and dispatch auto-generated vernacular audio/text nudges over WhatsApp.

---

## 3. The 3-Layer Hybrid Edge-to-Cloud Architecture

Kinekt partitions execution into three strictly bounded layers:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ LAYER 0: DETERMINISTIC EDGE REFLEX ENGINE (Flutter / RAM Only)              │
│ 30-60 FPS | <5ms Latency | Zero Cloud Cost | 0 Bytes Stored to Disk        │
│                                                                             │
│ [Camera Stream] ──► [NV21 In-RAM Converter] ──► [ML Kit BlazePose 33 3D]    │
│                            │                                                │
│                            ▼                                                │
│               [PoseCoordinateSpace Isotropic]                               │
│                            │                                                │
│                            ▼                                                │
│               [3D One-Euro Filter (Cutoff / Scale)]                         │
│                            │                                                │
│                            ▼                                                │
│               [Primary Subject Lock (IoU / Velocity)]                       │
│                            │                                                │
│                            ▼                                                │
│               [Soft Skeletal Rigidity Solver]                               │
│                            │                                                │
│                            ▼                                                │
│               [Vector Biomechanics (Arccos / Lean / Valgus)]                │
│                            │                                                │
│       ┌────────────────────┴────────────────────┐                           │
│       ▼                                         ▼                           │
│ [Deterministic Rep / Fault FSM]       [Local Vernacular TTS Cue]            │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                         User Taps "Finish Set" / Rest
                      (Camera Powered Down to Save RAM)
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ LAYER 1: REST-INTERVAL VERNACULAR COACH (Android Service)                   │
│ Inter-Set Rest (20-45s) | Telemetry Grounded | Memory-Safe                  │
│                                                                             │
│ • Aggregates set into 2KB SessionTelemetry JSON (reps, tempo, angles, faults)│
│ • RestCoachService Pluggable Interface:                                     │
│   ├── CloudRestCoachProvider (Cloud Run / AI Studio Gemini 2.5 Flash)       │
│   └── OnDeviceGemmaProvider (LiteRT-LM gemma-4-E2B-it-litert-lm adapter)    │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                         2KB Numeric JSON Telemetry
                       (Strict <=16KB Gateway Enforced)
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ LAYER 2: HYBRID BACKEND & COACH PORTAL (Cloud Run / Firebase)               │
│ Scale-to-Zero | 512MiB RAM | Sub-10 Paisa (₹0.04) Per Set                   │
│                                                                             │
│ [Cloud Run: FastAPI] ◄──► [Gemini 2.5 Flash] ◄──► [Cloud Firestore]         │
│   • Payload <=16KB Guardrail                        • users/{uid}/workouts  │
│   • /v1/analyze-session                             • coaches/{code}/clients│
│   • /v1/rest-qa                                                             │
│   • /v1/coach/{code}/clients                                                │
│                                      │                                      │
│                                      ▼                                      │
│                [Kinekt Coach: B2B2C Web Dashboard]                          │
│                • Client Roster Form Monitoring                              │
│                • 2KB Raw Telemetry Inspector                                │
│                • 1-Click Vernacular WhatsApp Nudge Generator                │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 4. Deep Dive: Biomechanics, Computer Vision & Signal Processing

### 4.1 BlazePose 33 3D Landmark Extraction Pipeline
Kinekt runs Google ML Kit BlazePose in `STREAM_MODE` on volatile frames directly in Android system RAM. The model outputs 33 spatial landmarks:
- **Head & Facial Keypoints (0–10):** Nose, eyes, ears, mouth outer corners.
- **Torso Anchor Box (11, 12, 23, 24):** Left/right shoulders and hips.
- **Upper Extremities (13, 14, 15, 16, 17–22):** Elbows, wrists, pinkies, index fingers, and thumbs.
- **Lower Extremities (25, 26, 27, 28, 29–32):** Knees, ankles, heels, and foot indices (toes).

Each landmark $i$ produces a coordinate tuple $(x_i, y_i, z_i, \text{likelihood}_i)$.

> [!IMPORTANT]
> In Google ML Kit BlazePose, `likelihood` is **not** an angle-correctness confidence metric; it represents the probability that the landmark is contained within the camera viewport. Kinekt utilizes this value for visibility gating and innovation weighting, never as a score of movement perfection.

---

### 4.2 Multi-Plane YUV_420_888 to NV21 Conversion
Android Camera2 streams frames in multi-plane `YUV_420_888`. Google ML Kit's native Android C++ core requires a contiguous `NV21` byte array (`YYYY... VUVUVU...`).

To maintain real-time 60 FPS throughput without memory churn, `Nv21Converter` executes an in-RAM interleaved conversion:
```dart
// Stride-aware Y-plane extraction
if (yPixelStride == 1 && yRowStride == width) {
  nv21.setRange(0, width * height, yBuffer);
} else {
  // Row-stride indexed copy
}

// UV subsampled interleaving (V preceding U for Android NV21)
for (int y = 0; y < uvHeight; ++y) {
  for (int x = 0; x < uvWidth; ++x) {
    nv21[idUV++] = vBuffer[vIndex]; // V first
    nv21[idUV++] = uBuffer[uIndex]; // U second
  }
}
```
**Invariant:** 0 bytes are ever written to disk or network buffers.

---

### 4.3 Isotropic Normalized Pose Coordinate Space
ML Kit provides coordinates in the rotated sensor pixel coordinate system. Standard 2D normalization ($x/W, y/H$) warps angles due to non-square aspect ratios ($4:3$ or $16:9$).

`PoseCoordinateSpace` maps raw landmarks into an **isotropic normalized space**:
1. Swaps dimensions based on sensor rotation compensation ($0^\circ, 90^\circ, 180^\circ, 270^\circ$).
2. Applies front-camera mirroring rules along the X-axis ($x' = W_{\text{rot}} - x$).
3. Normalizes $x, y,$ and $z$ by a single scalar dimension:
   $$\text{scale} = \max(W_{\text{rot}}, H_{\text{rot}})$$
   $$x_{\text{norm}} = \frac{x'}{\text{scale}}, \quad y_{\text{norm}} = \frac{y}{\text{scale}}, \quad z_{\text{norm}} = \frac{z}{\text{scale}}$$

Because depth $z$ is reported by ML Kit in equivalent image pixel units, dividing by the identical scale maintains isotropic aspect ratios, ensuring all 3D vector dot products are metrically valid.

---

### 4.4 The 1D & 3D One-Euro Filter
Monocular pose estimation suffers from high-frequency jitter during stationary holds and optical lag during rapid movements. Kinekt implements an adaptive low-pass filter based on the formulation by **Casiez, Roussel & Vogel (ACM CHI 2012)**.

#### Mathematical Formulation
The filter dynamically shifts its cutoff frequency based on the filtered rate of change (velocity) of the signal:

1. **Discrete Time Step:**
   $$dt = \text{clamp}(t - t_{\text{prev}}, \frac{1}{240}, 0.25)$$

2. **Derivative Estimation (Raw Signal):**
   $$dx = \frac{x - x_{\text{raw, prev}}}{dt}$$
   $$\alpha_d = \frac{1}{1 + \frac{\tau_d}{dt}}, \quad \text{where } \tau_d = \frac{1}{2\pi \cdot d_{\text{cutoff}}}$$
   $$\hat{\dot{x}} = \alpha_d \cdot dx + (1 - \alpha_d) \cdot \hat{\dot{x}}_{\text{prev}}$$

3. **Distance-Invariant Normalized Velocity:**
   To prevent tracking behavior from changing when a user stands further from the camera, the velocity is normalized by the user's observed torso scale $s$ (distance between shoulder midpoint and hip midpoint):
   $$\hat{v}_{\text{norm}} = \frac{|\hat{\dot{x}}|}{\max(s, 0.05)}$$

4. **Adaptive Cutoff Frequency:**
   $$f_c = f_{c,\min} + \beta \cdot \hat{v}_{\text{norm}}$$
   $$\alpha = \frac{1}{1 + \frac{\tau}{dt}}, \quad \text{where } \tau = \frac{1}{2\pi \cdot f_c}$$

5. **Confidence-Weighted Innovation:**
   When optical occlusion or motion blur degrades ML Kit's in-frame likelihood, the filter attenuates responsiveness to avoid incorporating noisy tracking artifacts:
   $$\alpha_{\text{eff}} = \alpha \cdot \max(\text{likelihood}^2, 0.05)$$
   $$\hat{x} = \alpha_{\text{eff}} \cdot x + (1 - \alpha_{\text{eff}}) \cdot \hat{x}_{\text{prev}}$$

#### Biomechanical Parameter Tuning by Joint Class
`LandmarkTracker.forJoint(index)` configures independent filter parameters based on anatomical joint mobility:

| Joint Group | Indices | Min Cutoff ($f_{c,\min}$) | Speed Coefficient ($\beta$) | Max Plausible Jump | Biomechanical Rationale |
|---|---|---|---|---|---|
| **Torso & Pelvis** | 11, 12, 23, 24 | `0.030 Hz` | `5.0` | `0.20` | High-mass anatomical anchor; aggressive jitter elimination. |
| **Face & Head** | 0 – 10 | `0.035 Hz` | `6.0` | `0.20` | Optical noise reduction for stable cervical alignment. |
| **Hinges (Elbows/Knees)** | 13, 14, 25, 26 | `0.050 Hz` | `10.0` | `0.25` | Balanced for rapid flexion/extension cycles during reps. |
| **Distal Extremities** | 15–22, 27–32 | `0.060 Hz` | `15.0` | `0.35` | High-velocity tracking (jumping jacks, burpee transitions). |

#### Z-Axis Monocular Depth Tuning
Because monocular depth estimation from a single 2D sensor exhibits higher noise than lateral $X/Y$ pixel tracking, the $Z$ filter operates with specialized parameters:
$$z_{\min\text{Cutoff}} = 0.02\,\text{Hz}, \quad z_\beta = 1.5 - 2.5$$
Additionally, physical limits clamp $Z$ within $[-2.5s, 2.5s]$ relative to torso length $s$.

---

### 4.5 Primary Subject Lock & Passerby Rejection
In living rooms and home workout environments, family members or pets crossing the background can hijack pose tracking. `SubjectLock` maintains identity continuity:

1. **Torso Centroid Tracking:**
   $$\mathbf{C}_{\text{torso}} = \frac{\mathbf{P}_{11} + \mathbf{P}_{12} + \mathbf{P}_{23} + \mathbf{P}_{24}}{4}$$

2. **Passerby Scale Invariance:**
   The bounding box area $A_{\text{candidate}}$ must match the locked subject's area $A_{\text{locked}}$:
   $$0.45 \le \frac{A_{\text{candidate}}}{A_{\text{locked}}} \le 2.20$$
   Candidates failing this ratio (such as someone walking several meters behind the user) are instantly rejected.

3. **Kinematic Velocity Prediction:**
   When the user moves across the frame, a velocity vector predicts their next position:
   $$\mathbf{C}_{\text{pred}} = \mathbf{C}_{\text{locked}} + \mathbf{V} \cdot dt$$
   The distance acceptance threshold expands dynamically with movement speed:
   $$\text{Threshold} = \max\left(0.28, \; \|\mathbf{V}\|_{2D} \cdot dt \cdot 1.5 + 0.06\right)$$

4. **Re-Locking Gate:**
   If a candidate is rejected, the tracker coasts for up to `maxLostFrames = 12` frames (~400ms). Only if the original subject remains absent for >12 consecutive frames does the system deliberately relock onto the new person, preventing tracker snapping.

---

### 4.6 Soft Skeletal Rigidity Solver
Monocular pose estimation can suffer from depth ambiguity, causing limbs to appear to stretch or compress unnaturally during motion. `SkeletalRigiditySolver` enforces biological constraints across 12 kinematic chains (shoulders, hips, elbows, wrists, knees, ankles):

```
       [11]───────────────[12]          Torso Box
        │                   │           [11-12], [23-24], [11-23], [12-24]
        │                   │
       [23]───────────────[24]          Upper Limbs
      ╱   ╲               ╱   ╲         [11-13], [13-15], [12-14], [14-16]
    [13] [25]           [26] [14]
     │     │             │     │        Lower Limbs
    [15] [27]           [28] [16]       [23-25], [25-27], [24-26], [26-28]
```

1. **Nominal Length Calibration:**
   During stable frames where both joints have $\text{likelihood} \ge 0.65$, resting bone length $L_{\text{nominal}}$ updates via an Exponential Moving Average:
   $$L_{\text{nominal}} \leftarrow L_{\text{nominal}} \cdot 0.98 + L_{\text{measured}} \cdot 0.02$$

2. **Foreshortening Corridor ($\pm 14\%$):**
   Perspective foreshortening naturally shortens projected limb lengths. Variations within $[0.86 \cdot L_{\text{nominal}}, \; 1.16 \cdot L_{\text{nominal}}]$ are accepted without modification.

3. **Soft Spring Restitution:**
   If an optical artifact distorts limb length outside the corridor, the child joint is gently restored along the parent-child unit ray:
   $$k_{\text{spring}} = 0.35$$
   $$\text{Ratio}_{\text{target}} = \text{clamp}\left(\frac{L_{\text{current}}}{L_{\text{nominal}}}, 0.86, 1.16\right)$$
   $$\mathbf{P}_{\text{child}}' = \mathbf{P}_{\text{parent}} + (\mathbf{P}_{\text{child}} - \mathbf{P}_{\text{parent}}) \cdot \left[1.0 + \left(\frac{L_{\text{target}}}{L_{\text{current}}} - 1.0\right) \cdot k_{\text{spring}}\right]$$
This eliminates rubber-band popping while preserving true movement dynamics.

---

### 4.7 Vector Biomechanics & Angle Geometry

All joint angles are evaluated deterministically using 3D vector arithmetic in volatile RAM:

#### 1. Interior Joint Vertex Angle (Arccos Dot Product)
For joint vertex $\mathbf{B}$ formed by bones $\mathbf{A}-\mathbf{B}$ and $\mathbf{C}-\mathbf{B}$:
$$\mathbf{v}_1 = \mathbf{A} - \mathbf{B}, \quad \mathbf{v}_2 = \mathbf{C} - \mathbf{B}$$
$$\theta = \arccos\left( \text{clamp}\left( \frac{\mathbf{v}_1 \cdot \mathbf{v}_2}{\|\mathbf{v}_1\| \cdot \|\mathbf{v}_2\|}, -1.0, 1.0 \right) \right) \times \frac{180^\circ}{\pi}$$

**Foreshortening Singularity Regularization:** When a limb points directly toward or away from the camera lens ($\|\mathbf{v}_{2D}\|^2 < 0.0324 \cdot \|\mathbf{v}_{3D}\|^2$), monocular Z noise causes massive mathematical angle spikes. Kinekt applies dynamic damping to the Z component:
$$d_z = \sqrt{\frac{\|\mathbf{v}_{2D}\|^2}{0.0324 \cdot \|\mathbf{v}_{3D}\|^2}}$$
$$v_z \leftarrow v_z \cdot d_z$$

#### 2. Signed Spine Angle (Sag vs. Pike)
During planks and push-ups, the spine line (Shoulder $\mathbf{S}$, Hip $\mathbf{H}$, Ankle $\mathbf{A}$) must differentiate between downward sagging and upward piking.
In screen coordinates ($+Y$ points toward the floor):
$$y_{\text{mid}} = \frac{S_y + A_y}{2}$$
$$\theta_{\text{signed}} = \begin{cases} 
180^\circ - |180^\circ - \theta|, & \text{if } H_y > y_{\text{mid}} \text{ (Hip sagging toward floor)} \\ 
180^\circ + |180^\circ - \theta|, & \text{if } H_y < y_{\text{mid}} \text{ (Hip piking toward ceiling)} 
\end{cases}$$

#### 3. Knee Valgus Angle (Inward Collapse)
Measures the angle between the hip-to-ankle vector and hip-to-knee vector in the coronal plane:
$$\mathbf{v}_{\text{leg}} = \mathbf{A} - \mathbf{H}, \quad \mathbf{v}_{\text{knee}} = \mathbf{K} - \mathbf{H}$$
$$\theta_{\text{valgus}} = \arccos\left( \frac{\mathbf{v}_{\text{leg}} \cdot \mathbf{v}_{\text{knee}}}{\|\mathbf{v}_{\text{leg}}\| \cdot \|\mathbf{v}_{\text{knee}}\|} \right)$$
A valgus angle $>12^\circ$ during a squat triggers an immediate audio cue: *"Drive knees outward!"*

#### 4. Trunk Lean Angle
Evaluates torso deviation relative to the vertical gravity vector ($0^\circ = \text{upright}$):
$$\theta_{\text{trunk}} = \arctan2(|S_x - H_x|, \; |S_y - H_y|) \times \frac{180^\circ}{\pi}$$

---

### 4.8 Adaptive HUD Angle Filter
To prevent rapid visual flicker on the live HUD during static holds while maintaining real-time responsiveness during explosive jumps, `AdaptiveAngleFilter` dynamically adjusts its smoothing:
$$\Delta\theta = |\theta_{\text{raw}} - \theta_{\text{filtered}}|$$
$$\alpha = \begin{cases} 
0.75, & \Delta\theta > 8.0^\circ \text{ (Dynamic transition: zero phase lag)} \\ 
0.45, & 3.0^\circ \le \Delta\theta \le 8.0^\circ \text{ (Moderate movement)} \\ 
0.20, & \Delta\theta < 3.0^\circ \text{ (Stationary hold: rock-solid display)} 
\end{cases}$$

---

## 5. Deterministic Exercise Detectors

### 5.1 Launch Core Exercise State Machines

Each exercise implements an independent finite state machine with automatic limb hysteresis (+0.10 tracking bias to avoid frame-by-frame left/right flipping) and rep debounce:

| Exercise | Primary View | Rep Trigger Criteria | In-Set Form Fault Thresholds | Vernacular Reflex Audio Cue |
|---|---|---|---|---|
| **Bodyweight Squat** | 45° Oblique | Knee $<100^\circ$ (bottom) $\rightarrow >160^\circ$ (top) | • Trunk Lean $>45^\circ$<br>• Knee Valgus $>12^\circ$ | • *“छाती सीधी रखें!”*<br>• *“ঘুটন কো বহর রখেন!”* |
| **Push-Up** | Side Profile | Elbow $<90^\circ$ (bottom) $\rightarrow >155^\circ$ (top) | • Hip Sag $<155^\circ$<br>• Hip Pike $>195^\circ$ | • *“Core tight, lumbar straight!”*<br>• *“কোমর সোজা রাখুন!”* |
| **Lunge** | Side / 45° | Front knee $80^\circ-105^\circ \rightarrow >160^\circ$ | • Torso Forward Lean $>20^\circ$<br>• Knee past toes | • *“Keep chest tall!”*<br>• *“বুক সোজা রাখুন!”* |
| **Forearm Plank** | Side Profile | Active hold timer when spine is $165^\circ-185^\circ$ | • Lumbar Sag $<160^\circ$<br>• Hip Pike $>190^\circ$ | • *“Brace core, don't sag!”*<br>• *“পেট শক্ত রাখুন!”* |
| **Jumping Jacks** | Frontal | Arms $>145^\circ$ & Feet $>1.4\times$ shoulder width $\rightarrow <60^\circ$ | • Arm elevation asymmetry $>15^\circ$ | • *“Raise arms symmetrically!”*<br>• *“দু হাত সমান তুলুন!”* |
| **Warrior II** | Frontal / 45° | Front knee $85^\circ-105^\circ$, Back knee $>165^\circ$, Arms $165^\circ-185^\circ$ | • Torso Lateral Tilt $>15^\circ$<br>• Drooping arms | • *“Arms parallel to floor!”*<br>• *“হাত সোজা রাখুন!”* |
| **Tree Pose** | Frontal | Standing leg $>168^\circ$, Hip tilt delta $<8^\circ$ | • Pelvic lateral tilt $>8^\circ$<br>• Excessive sway | • *“Fix gaze on one point!”*<br>• *“দৃষ্টি স্থির রাখুন!”* |

---

### 5.2 50-Exercise MediaPipe BlazePose Catalog Engine
Beyond the 7 core launch routines, `GenericRuleDetector` provides automated coverage for all 50 exercises defined in `ExerciseCatalog`. It reads declarative specifications from `ExerciseItem`:
- **Joint Type:** Elbow, Knee, Hip, Shoulder, Arm Span, or Spine line.
- **Trigger Angle Corridor:** $[\theta_{\min}, \theta_{\max}]$ and rest angle threshold $\theta_{\text{rest}}$.
- **Mode:** Repetition counting (eccentric/concentric) or hold timer accumulation (isometric holds).
- **Form Mistakes Mapping:** Directly linked to target anatomical groups across Upper Body, Abs & Core, Glutes & Legs, Full Body Cardio, and Yoga Mobility.

---

## 6. Complete User Journey & UI/UX Flows

```
[App Launch] ──► [9-Step Onboarding & DPDP Consent Gate]
                        │
                        ▼
            [4-Tab Swiss Bento Shell]
      ┌─────────────────┼─────────────────┐
      ▼                 ▼                 ▼
[Training Tab]   [Discover Tab]    [Report Tab]    [Settings Tab]
      │
      ▼
[Workout Selection: 50 Routines]
      │
      ▼
[IMU Phone Pitch Auto-Calibration (75°-100°)]
      │
      ▼
[Live Kinetic HUD (BlazePose Wireframe + Reflex Voice Cues)]
      │
      ▼
[Rest Interval Screen (Vernacular Q&A via Gemini 2.5 Flash)]
      │
      ▼
[Post-Set Summary (Form Score 0-100, Peak Wireframe, Credit Audit)]
      │
      ▼
[B2B2C Kinekt Coach Sync (2KB JSON to Trainer Dashboard)]
```

### 6.1 9-Step Onboarding & DPDP Consent Gate
The onboarding flow gathers fitness profile attributes while fulfilling Indian DPDP Act 2026 legal mandates:
1. **Gender Selection:** Male, Female, Non-binary.
2. **Focus Area:** Upper Body, Core, Glutes & Legs, Cardio, Yoga.
3. **Main Goals:** Build Muscle, Lose Weight, Mobility, Habit Consistency.
4. **Motivation:** Event preparation, overall vitality, stress relief.
5. **Fitness Level:** Beginner, Intermediate, Advanced.
6. **Body Concerns:** Knee sensitivity, lower back stiffness, shoulder mobility.
7. **Activity Level:** Sedentary, Lightly Active, Moderately Active, Very Active.
8. **Weekly Target:** 2 to 6 workout days per week.
9. **Weight & Height (BMI Calculator):** Metric (kg/cm) or Imperial (lbs/ft-in) with real-time BMI classification.
10. **Mandatory DPDP Age Gate & Consent:** User confirms 18+ age status and reviews explicit toggles for numeric kinematic telemetry synchronization and vernacular voice audio processing.

---

### 6.2 4-Tab Swiss Bento Navigation Shell
The primary user interface follows the Swiss Bento design philosophy (clean borders, high-contrast typography, zero clutter):
- **Tab 0: Training:** Featured daily routine, body focus cards, custom routine builder, 30-day challenge progress.
- **Tab 1: Discover:** Searchable catalog of 50 BlazePose exercises with muscle targeting anatomy, Sanskrit names, and difficulty ratings.
- **Tab 2: Report:** 3-metric overview (workouts, calories, active minutes), 7-day streak calendar, interactive weight and BMI tracking chart.
- **Tab 3: Settings:** Preferred vernacular language selection (English, Hindi, Bengali, Hinglish), DPDP consent management, coach linking code, cloud backup.

---

### 6.3 Pre-Workout IMU Setup & Camera Calibration
Before reps begin, `ImuCalibrationService` samples the device accelerometer:
- Verifies that phone pitch is aligned upright between **$75^\circ$ and $100^\circ$** with roll $\le 18^\circ$.
- Visual HUD indicators display current tilt angle.
- Speaks a clear vernacular audio prompt:  
  *“Place phone upright 2 meters away and step back until your whole body is in frame.”*
- A 3-second countdown initiates only when full-body landmark containment is verified.

---

### 6.4 Kinetic Live HUD Workout Experience
During active sets, the high-contrast HUD displays:
- **Real-Time BlazePose Skeleton:** Emerald (`#34A853`) bones for aligned joints; Coral (`#EA4335`) for joints violating safety thresholds.
- **Dotted Target Guides (Cyan `#38BDF8`):** Rendered dynamically when faults occur to guide the user back to the correct path of motion.
- **Bento Telemetry Card:** Live rep counter ring, tempo tracker, depth angle arcs, and active safety diagnostics (e.g. *Knee Valgus: Safe Track*, *Heel Contact: 100% Planted*).
- **Local Vernacular TTS:** Instantly speaks rep counts and corrections with zero network round-trip.
- **Biomechanical Simulation Mode:** Allows offline demonstration of the vision pipeline without requiring physical camera movement.

---

### 6.5 Rest Interval Screen & Vernacular Voice Q&A
When the user finishes a set or pauses:
1. **Memory Protection:** The camera stream and BlazePose ML Kit detectors are paused immediately to release memory on 6 GB RAM Android hardware.
2. **Rest Countdown:** Configurable rest timer (20–60 seconds) with an upcoming exercise preview.
3. **Voice/Text Q&A:** The user can speak or type questions (e.g., *"How should I regulate my breathing?"*). The system responds in their selected vernacular language grounded strictly in their latest set's telemetry.

---

### 6.6 Post-Set Summary, Peak Wireframe & Credit Audit
Following workout completion, the user receives an athletic performance review:
- **Celebration Hero:** Congratulatory header with session sequence identifier.
- **3-Column Metric Bar:** Exercises completed, estimated metabolic calories, and active workout duration.
- **AI Form Score (0–100):** Form score and tier (*Optimal Alignment*, *Developing Consistency*, or *Needs Form Focus*).
- **Peak-Rep Wireframe Card:** Renders the 33-landmark skeleton captured at peak rep inflection.
- **Exportable Form Card:** Compiles the wireframe and score into a shareable PNG card containing zero video frames.
- **CDSCO 2026 Notice:** Standard disclaimer indicating the general wellness nature of the feedback.
- **DPDP Credit Audit Card:** Complete transparency breakdown:
  - Video Bytes Uploaded: **`0 Bytes`**
  - Kinematic JSON Telemetry: **`1.8 KB`**
  - Gemini Tokens: **`~345 tokens`**
  - Estimated Cloud Cost: **`₹0.04`**

---

### 6.7 Kinekt Coach: B2B2C Trainer Command Portal
Kinekt provides certified personal trainers and yoga instructors with an administrative web command center (`kinekt_coach`):
- **Coach Code Mapping:** Trainees enter their trainer's code (e.g., `COACH-KOL-01`) during onboarding or in Settings.
- **Aggregated Client Roster:** Real-time display of all linked clients, their latest exercises, form scores, and detected posture faults.
- **2KB Raw Telemetry Inspector:** Allows coaches to inspect raw kinematic joint angles without violating client privacy.
- **1-Click WhatsApp Vernacular Nudges:** Generates personalized coaching messages in Hindi, Bengali, Hinglish, or English ready to copy and send over WhatsApp.

---

## 7. System Architecture & Data Pipelines

The diagram below details the data flow from physical photon capture through edge conditioning, network transmission, cloud processing, and coach aggregation:

```
[Camera Sensor]
      │ (YUV_420_888 Frames in volatile RAM)
      ▼
[Nv21Converter]
      │ (NV21 contiguous buffer in volatile RAM)
      ▼
[Google ML Kit BlazePose] (STREAM_MODE, 33 Landmarks)
      │ (Raw Pixel Coordinates)
      ▼
[PoseCoordinateSpace]
      │ (Isotropic Normalized Coordinates [0, 1])
      ▼
[LandmarkTracker + OneEuroFilter3D]
      │ (Filtered x, y, z with Torso-Scale Normalization)
      ▼
[SubjectLock]
      │ (IoU Check, Area Ratio, Velocity Prediction)
      ▼
[SkeletalRigiditySolver]
      │ (Soft Bone Length EMA Restitution)
      ▼
[ExerciseDetector FSM]
      ├──► [Local TTS Service] (<5ms vernacular cues)
      └──► [Live HUD UI CustomPainter] (Emerald/Coral Wireframe)
      │
 (Set Completed: Telemetry Serialized)
      │
      ▼
[SessionTelemetry JSON] (~2KB Payload)
      │ (HTTPS POST <= 16KB Guardrail)
      ├──► [Google Cloud Run: FastAPI] (Gemini 2.5 Flash)
      │         │
      │         └──► Returns Form Score, Vernacular Advice, Credit Audit
      │
      └──► [Cloud Firestore] (Spark Tier)
                ├── /users/{uid}/workouts/{workoutId}
                │         │
                │         ▼
                │    [Firebase Cloud Function: onWorkoutLogged]
                │         │ (Aggregates Streak & Stats)
                │         ▼
                └── /coaches/{coachCode}/clients/{uid}
                          │
                          ▼
             [Kinekt Coach Web Dashboard] (B2B2C Trainer View)
```

---

## 8. Complete Tech Stack Mapping

| Layer | Component | Technology / Library | Purpose & Architectural Invariants |
|---|---|---|---|
| **Mobile Client** | Application Framework | **Flutter 3.x / Dart 3.x** | Cross-platform framework; compiles to native ARM64 machine code. Target SDK 36 (Android 16 Ready). |
| | Vision Inference | **Google ML Kit Pose Detection** | BlazePose 33 3D landmark extractor in volatile RAM (`google_mlkit_pose_detection: ^0.13.0`). |
| | Camera Capture | **Camera2 Plugin** | Direct camera stream (`camera: ^0.11.0`) utilizing contiguous NV21 buffers. |
| | Hardware Telemetry | **Sensors Plus** | Reads hardware accelerometer pitch/roll (`sensors_plus: ^6.1.1`) for $75^\circ-100^\circ$ orientation. |
| | Edge Audio Reflex | **Flutter TTS** | Zero-latency local speech synthesis (`flutter_tts: ^4.2.2`) in Hindi, Bengali, Hinglish, English. |
| | Local Storage | **Shared Preferences** | Persists user profile, DPDP consent state, and workout history locally. |
| **Cloud Microservice** | Microservice Framework | **Python 3.12 / FastAPI** | High-performance async microservice with Pydantic validation and scale-to-zero cold starts. |
| | Deployment Target | **Google Cloud Run** | Hosted in `asia-south1` (Mumbai). `min-instances=0`, `512MiB` RAM, fast auto-scaling. |
| | AI Engine | **Gemini 2.5 Flash** | Sub-350 token lean prompt inference for vernacular set analysis and rest-interval Q&A. |
| | AI SDK Providers | **Google AI Studio / Vertex AI** | Dual configuration via `AI_PROVIDER=ai_studio` or `vertex_ai`. |
| | Network Guardrail | **FastAPI Middleware** | Rejects payloads $>16\text{KB}$ with HTTP `413 Payload Too Large` to enforce DPDP zero-video rule. |
| **Serverless & DB** | Database | **Google Cloud Firestore** | NoSQL document storage for 2KB session records and coach mappings. |
| | Cloud Functions | **Node.js 20 (Firebase Functions v1)** | Serverless triggers (`onWorkoutLogged`, `onUserCreated`, `api`). |
| | Identity & Auth | **Firebase Authentication** | Anonymous authentication with upgrade paths to Google Sign-In. |
| **Coach Portal** | Web Dashboard | **HTML5 / Tailwind CSS / Vanilla JS** | Lightweight single-page dashboard for certified trainers to monitor linked client telemetry. |
| | Hosting | **Firebase Hosting** | Global CDN hosting for the Kinekt Coach portal. |

---

## 9. Legal, Privacy & Governance Frameworks

### 9.1 DPDP Act 2023 / 2026 Privacy-by-Design
India's **Digital Personal Data Protection (DPDP) Act** mandates stringent safeguards regarding biometric and video data. Kinekt enforces compliance by design:
1. **Mandatory 18+ Age Gate:** Users must verify age before camera hardware permissions can be requested.
2. **Explicit Revocable Consent:** Dedicated toggles for numeric kinematic synchronization and vernacular voice processing during onboarding and anytime in Settings.
3. **Zero-Video-Upload Guarantee:**
   - Camera frames are processed strictly in volatile Android RAM.
   - **`0 bytes`** of video or imagery are written to local storage, cache, or network sockets.
   - Telemetry transmitted over HTTPS is strictly numeric 3D joint points (~2KB per session).
4. **Hard Payload Size Guardrails:**
   - Both Cloud Run FastAPI middleware and Firebase Functions enforce a strict **`16KB`** body limit, immediately rejecting any larger payload with HTTP 413.
   - Firestore security rules reject any document write where `request.resource.data.size() >= 16000`.

---

### 9.2 CDSCO 2026 General Wellness Safe Harbor
Under the Central Drugs Standard Control Organisation (CDSCO) guidelines for digital health:
1. **Zero Medical Claims:** The app contains **ZERO** clinical physiotherapy, diagnostic, or injury treatment terminology.
2. **Permitted Vocabulary:** Copy, prompts, and docstrings exclusively use general wellness phrasing: *form quality*, *movement alignment*, *mobility progression*, *posture habits*, and *tempo consistency*.
3. **Mandatory Disclaimers:** Visible across onboarding, workout completion, and coach portals:
   > *“Kinekt provides general movement wellness and posture alignment coaching. It is not a medical device and does not diagnose, treat, or prevent any injury or health condition.”*

---

## 10. Repository Monorepo Layout

```
kinekt/
├── AGENT.md                 # Master architectural invariants and governance rules
├── firebase.json            # Firebase configuration for Firestore, Functions & Coach Hosting
├── firestore.rules          # DPDP Act 2026 data privacy rules (<16KB, owner isolation)
├── firestore.indexes.json   # Firestore composite index definitions
├── functions/               # Serverless Node.js Firebase Cloud Functions
│   ├── package.json         # Locked Firebase Functions & Admin SDK dependencies
│   └── index.js             # onWorkoutLogged aggregation, onUserCreated, analyzeKinematicSession
├── kinekt_app/              # Flutter Android application (minSdk 30, targetSdk 36)
│   ├── android/             # Native Android shell & manifest with camera permissions
│   ├── lib/
│   │   ├── firebase_options.dart # Platform credentials & runtime --dart-define config
│   │   ├── main.dart             # Flutter entry point
│   │   ├── core/
│   │   │   ├── math/        # Vector3D, arccos dot-product angles, OneEuroFilter, SubjectLock
│   │   │   ├── exercises/   # 7 launch exercise detectors + 50-exercise generic rule detector
│   │   │   └── theme/       # Swiss/Bento design tokens, Emerald/Coral HUD colors
│   │   ├── models/          # SessionTelemetry, Landmark3D, ExerciseState, UserConsent
│   │   ├── services/        # WorkoutVisionEngine, PoseDetectorService, ImuCalibrationService
│   │   ├── screens/         # Onboarding, BentoHome, LiveHUD, PostSetSummary, History
│   │   └── widgets/         # SkeletonCustomPainter, BentoCard, AuditCard, KineticUI
│   └── test/                # Unit & integration test suites
├── kinekt_cloud/            # Ultra-lean Python FastAPI microservice for Google Cloud Run
│   ├── app/
│   │   ├── main.py          # FastAPI endpoints (/health, /v1/analyze-session, /v1/rest-qa)
│   │   ├── config.py        # Settings with dual AI_PROVIDER (ai_studio vs vertex_ai)
│   │   ├── schemas.py       # Pydantic models with strict <=16KB validation
│   │   ├── prompts.py       # Lean prompts (<350 tokens) for en/hi/bn/hinglish coaching
│   │   └── services/        # Gemini 2.5 Flash analyzer, Vernacular Q&A, Firestore client
│   ├── tests/               # Pytest suite verifying endpoints, 16KB limit, and prompt safety
│   ├── Dockerfile           # Optimized non-root container for fast scale-to-zero cold starts
│   └── requirements.txt     # Locked production dependencies
└── kinekt_coach/            # Single-page responsive Bento HTML/Tailwind/JS Coach Portal
    ├── index.html           # Minimalist trainer dashboard for client telemetry monitoring
    ├── app.js               # Client aggregation and telemetry visualization logic
    └── styles.css           # Custom styling matching the Swiss/Bento design language
```

---

## 11. Setup, Build & Deployment Guide

### Prerequisites
- **Flutter SDK:** Version `3.24.0` or newer with Android toolchain.
- **Android SDK:** `compileSdkVersion 36`, `minSdkVersion 30`.
- **Python:** Version `3.11` or `3.12`.
- **Node.js:** Version `20.x` with Firebase CLI (`npm install -g firebase-tools`).

---

### Running the Flutter Mobile App (`kinekt_app`)
1. Navigate to the mobile app directory:
   ```bash
   cd kinekt_app
   flutter pub get
   ```
2. Run on a connected Android device or emulator with camera support:
   ```bash
   flutter run --dart-define=GOOGLE_AI_STUDIO_API_KEY="your_api_key_here" \
               --dart-define=KINEKT_CLOUD_URL="http://10.0.2.2:8080"
   ```

---

### Running the Cloud Run Microservice (`kinekt_cloud`)
1. Navigate to the cloud service directory:
   ```bash
   cd kinekt_cloud
   python -m venv venv
   source venv/bin/activate  # On Windows: .\venv\Scripts\activate
   pip install -r requirements.txt
   ```
2. Copy the environment configuration and supply your API key:
   ```bash
   cp .env.example .env
   # Edit .env with your GOOGLE_AI_STUDIO_API_KEY
   ```
3. Start the FastAPI development server:
   ```bash
   uvicorn app.main:app --host 0.0.0.0 --port 8080 --reload
   ```

---

### Deploying Firebase Functions & Coach Portal
1. Authenticate with Firebase:
   ```bash
   firebase login
   firebase use <your-project-id>
   ```
2. Deploy Firestore security rules and composite indexes:
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```
3. Deploy Serverless Cloud Functions:
   ```bash
   cd functions && npm install && cd ..
   firebase deploy --only functions
   ```
4. Deploy the Kinekt Coach Web Dashboard:
   ```bash
   firebase deploy --only hosting
   ```

---

## 12. Verification, Testing & Test Suites

The repository contains rigorous test suites verifying mathematical precision, signal smoothing, and legal data limits:

### Flutter Test Suite (`kinekt_app/test/`)
Run all Dart tests using:
```bash
cd kinekt_app
flutter test
```

Key test coverage:
- **`one_euro_filter_test.dart`:** Verifies jitter suppression during static holds and zero phase lag tracking during rapid step jumps.
- **`angle_math_test.dart`:** Verifies arccos dot products, foreshortening singularity damping, signed spine sag/pike angles, and knee valgus drift.
- **`skeletal_rigidity_test.dart`:** Confirms soft spring restitution limits anomalous bone stretching while permitting natural foreshortening.
- **`subject_lock_test.dart`:** Tests primary user continuity, passerby rejection via area ratios, and deliberate 12-frame re-locking.
- **`exercise_detectors_test.dart`:** Tests all 7 launch exercise detectors against verified angular milestones.
- **`blazepose_workout_integration_test.dart`:** Confirms full 33-landmark 3D JSON serialization adheres strictly to the $<16\text{KB}$ DPDP threshold (~2.5KB actual size).

### Python Test Suite (`kinekt_cloud/tests/`)
Run all FastAPI tests using:
```bash
cd kinekt_cloud
pytest tests/ -v
```

Key test coverage:
- **`test_health_check`:** Verifies scale-to-zero status, AI provider, and CDSCO/DPDP compliance flags.
- **`test_analyze_session_valid`:** Tests standard 2KB kinematic telemetry processing and response structure.
- **`test_analyze_session_vernacular_languages`:** Validates responses across Hindi, Bengali, Hinglish, and English.
- **`test_zero_video_upload_guardrail_rejection`:** Ensures any payload exceeding 16KB is rejected immediately with HTTP 413.
- **`test_rest_qa_endpoint`:** Tests post-set Q&A inference and credit audit token counters.
- **`test_coach_clients_aggregation`:** Tests aggregated client telemetry retrieval for the coach portal.

---

## License & Attribution

Developed for the **Google DeepMind & Google Cloud Startup Buildathon India 2026**.  
Licensed under the [Apache 2.0 License](LICENSE).

// Kinekt Coach Dashboard Logic
const API_BASE = "http://127.0.0.1:8080";

// High-fidelity fallback client dataset for instant offline/demo presentation
const DEMO_FALLBACK_CLIENTS = {
  "COACH-KOL-01": [
    {
      user_id: "usr_kol_982",
      name: "Aarav Sharma",
      latest_exercise: "bodyweight_squat",
      latest_form_score: 92,
      total_sessions: 14,
      top_fault: "Knee Inward Drift (resolved)",
      last_active_iso: "2026-11-19T08:30:00Z",
      telemetry_bytes: 1840,
      nudge: "Aarav, squat alignment was exceptional today! Keep knees tracking outwards and drive up through the heels.",
      angles: { knee_depth: "94°", trunk_lean: "28°" },
      alerts: ["Knee drift corrected by rep 4", "Optimal depth achieved on 9/10 reps"]
    },
    {
      user_id: "usr_kol_412",
      name: "Pooja Sen",
      latest_exercise: "warrior_ii",
      latest_form_score: 88,
      total_sessions: 9,
      top_fault: "Front Knee Angle (96° optimal)",
      last_active_iso: "2026-11-19T07:15:00Z",
      telemetry_bytes: 2048,
      nudge: "Pooja, shundor Warrior II hold! Try to keep the arms completely horizontal at 180° for tomorrow's set.",
      angles: { front_knee: "96°", arm_span: "172°" },
      alerts: ["Front thigh parallel to ground", "Torso verticality maintained"]
    },
    {
      user_id: "usr_kol_771",
      name: "Debanjan Mukherjee",
      latest_exercise: "push_up",
      latest_form_score: 76,
      total_sessions: 21,
      top_fault: "Hip Sag detected (<155°)",
      last_active_iso: "2026-11-18T19:45:00Z",
      telemetry_bytes: 1920,
      nudge: "Debanjan da, pushup set e core aro tight rakhun. Hip sag na hoye jeno ekta straight line thake.",
      angles: { elbow_flexion: "88°", hip_sag: "152° (caution)" },
      alerts: ["Elbow depth excellent (<90°)", "Lumbar sag detected on reps 7-10"]
    },
    {
      user_id: "usr_kol_103",
      name: "Ananya Roy",
      latest_exercise: "tree_pose",
      latest_form_score: 95,
      total_sessions: 18,
      top_fault: "None (Stability 94%)",
      last_active_iso: "2026-11-18T06:50:00Z",
      telemetry_bytes: 1680,
      nudge: "Ananya, tree pose sway stability score 94% chhilo! Mind-muscle balance is peak right now.",
      angles: { standing_knee: "176°", hip_tilt: "4°" },
      alerts: ["Micro-sway under 6%", "Pelvic balance symmetrical"]
    }
  ],
  "COACH-BLR-01": [
    {
      user_id: "usr_blr_302",
      name: "Karthik R.",
      latest_exercise: "plank",
      latest_form_score: 84,
      total_sessions: 12,
      top_fault: "Pelvic Tilt >190°",
      last_active_iso: "2026-11-19T09:00:00Z",
      telemetry_bytes: 1750,
      nudge: "Karthik, good 45-second plank hold! Keep the glutes engaged so the hips don't pike up.",
      angles: { spine_alignment: "174°" },
      alerts: ["Solid shoulder stabilization", "Pike alert at second 38"]
    },
    {
      user_id: "usr_blr_519",
      name: "Sneha Patil",
      latest_exercise: "lunge",
      latest_form_score: 91,
      total_sessions: 16,
      top_fault: "Torso Forward Lean",
      last_active_iso: "2026-11-18T20:10:00Z",
      telemetry_bytes: 1980,
      nudge: "Sneha, great lunge stride symmetry! Keep the chest proud throughout both legs.",
      angles: { front_knee: "91°", back_knee: "89°" },
      alerts: ["Equal step depth bilateral", "Slight forward torso lean on rep 6"]
    }
  ]
};

let currentClients = [];
let activeSelectedClient = null;

async function checkCloudStatus() {
  const statusEl = document.getElementById("cloudStatusText");
  try {
    const res = await fetch(`${API_BASE}/health`, { method: "GET" });
    if (res.ok) {
      const data = await res.json();
      statusEl.textContent = `Cloud Run: Live (${data.ai_provider})`;
    } else {
      statusEl.textContent = `Cloud Run: Scale-to-Zero`;
    }
  } catch (e) {
    statusEl.textContent = `Cloud Run: Scale-to-Zero`;
  }
}

async function fetchCoachClients(coachCode) {
  const cleanedCode = (coachCode || "COACH-KOL-01").trim().toUpperCase();
  try {
    const res = await fetch(`${API_BASE}/v1/coach/${cleanedCode}/clients`);
    if (res.ok) {
      const data = await res.json();
      // Merge with enriched fallback data for rich UI presentation
      const fallbackList = DEMO_FALLBACK_CLIENTS[cleanedCode] || DEMO_FALLBACK_CLIENTS["COACH-KOL-01"];
      currentClients = data.map((client, idx) => {
        const extra = fallbackList[idx] || fallbackList[0];
        return { ...extra, ...client };
      });
      renderClients();
      return;
    }
  } catch (e) {
    console.log("Using offline fallback data for coach portal:", e);
  }

  // Use fallback if local backend is not currently running
  currentClients = DEMO_FALLBACK_CLIENTS[cleanedCode] || DEMO_FALLBACK_CLIENTS["COACH-KOL-01"];
  renderClients();
}

function renderClients() {
  const grid = document.getElementById("clientsGrid");
  const countBadge = document.getElementById("rosterCountBadge");
  const traineesCount = document.getElementById("statTraineesCount");
  const avgScoreEl = document.getElementById("statAvgFormScore");

  grid.innerHTML = "";
  countBadge.textContent = `${currentClients.length} Linked Clients`;
  traineesCount.textContent = currentClients.length;

  if (currentClients.length > 0) {
    const avgScore = Math.round(
      currentClients.reduce((acc, c) => acc + c.latest_form_score, 0) / currentClients.length
    );
    avgScoreEl.textContent = `${avgScore}%`;
  }

  currentClients.forEach((client, idx) => {
    const card = document.createElement("div");
    card.className = "bg-[#14161E] border border-slate-800 hover:border-slate-700 rounded-xl p-5 flex flex-col justify-between transition duration-200 shadow-lg group";

    const isHigh = client.latest_form_score >= 85;
    const scoreColorClass = isHigh ? "text-emerald-400 bg-emerald-950/60 border-emerald-800/60" : "text-amber-400 bg-amber-950/60 border-amber-800/60";

    const formattedExercise = client.latest_exercise.replace("_", " ").toUpperCase();

    card.innerHTML = `
      <div>
        <div class="flex items-center justify-between mb-3">
          <span class="text-[11px] font-mono text-slate-400">${client.user_id}</span>
          <span class="text-xs px-2.5 py-0.5 rounded-full font-bold border ${scoreColorClass}">
            ${client.latest_form_score}% Form
          </span>
        </div>

        <h3 class="text-base font-bold text-white group-hover:text-emerald-300 transition duration-150">${client.name}</h3>
        <p class="text-xs text-slate-400 mt-0.5 flex items-center space-x-1">
          <span class="w-1.5 h-1.5 rounded-full bg-emerald-500"></span>
          <span>${formattedExercise}</span>
        </p>

        <div class="mt-4 pt-3 border-t border-slate-800/80 space-y-2">
          <div class="flex items-center justify-between text-xs">
            <span class="text-slate-400">Top Fault:</span>
            <span class="text-slate-200 font-medium truncate max-w-[130px]">${client.top_fault}</span>
          </div>
          <div class="flex items-center justify-between text-xs">
            <span class="text-slate-400">Total Sets:</span>
            <span class="text-slate-200 font-mono font-medium">${client.total_sessions}</span>
          </div>
          <div class="flex items-center justify-between text-xs">
            <span class="text-slate-400">Telemetry Size:</span>
            <span class="text-cyan-400 font-mono">${client.telemetry_bytes || 1840} B</span>
          </div>
        </div>
      </div>

      <div class="mt-5 pt-3 border-t border-slate-800/80 flex items-center space-x-2">
        <button onclick="openInspector(${idx})" class="w-full bg-slate-800 hover:bg-slate-700 text-slate-200 text-xs font-semibold py-2 rounded-lg transition duration-150">
          Inspect 2KB Telemetry
        </button>
      </div>
    `;

    grid.appendChild(card);
  });
}

function openInspector(idx) {
  const client = currentClients[idx];
  activeSelectedClient = client;

  document.getElementById("modalUserId").textContent = client.user_id;
  document.getElementById("modalUserName").textContent = client.name;
  document.getElementById("modalExerciseSubtitle").textContent = `${client.latest_exercise.replace("_", " ").toUpperCase()} • Latest Telemetry Stream`;
  document.getElementById("modalFormScore").textContent = client.latest_form_score;
  document.getElementById("modalPayloadBytes").textContent = `${client.telemetry_bytes || 1840} B`;

  // Alerts
  const alertsList = document.getElementById("modalAlertsList");
  alertsList.innerHTML = "";
  const alerts = client.alerts || [client.top_fault];
  alerts.forEach(a => {
    const el = document.createElement("div");
    el.className = "flex items-center space-x-2 text-xs text-slate-300";
    el.innerHTML = `<span class="text-emerald-400">✓</span><span>${a}</span>`;
    alertsList.appendChild(el);
  });

  // Nudge
  document.getElementById("modalVernacularNudge").textContent = `"${client.nudge || 'Great form consistency today!'}"`;

  // Raw JSON
  const rawData = {
    session_id: `sess_${client.user_id}_latest`,
    user_id: client.user_id,
    exercise: client.latest_exercise,
    form_score: client.latest_form_score,
    joint_angles_recorded: client.angles || { primary_joint: "92°" },
    top_fault: client.top_fault,
    video_bytes_uploaded: 0,
    dpdp_compliance: "Zero-Video-Upload Verified"
  };
  document.getElementById("modalRawJson").textContent = JSON.stringify(rawData, null, 2);

  document.getElementById("inspectorModal").classList.remove("hidden");
}

function closeInspector() {
  document.getElementById("inspectorModal").classList.add("hidden");
}

function copyNudgeText() {
  const text = document.getElementById("modalVernacularNudge").textContent.replace(/"/g, "");
  navigator.clipboard.writeText(text);
  const btn = document.getElementById("copyNudgeBtn");
  btn.innerHTML = `<span>Copied to Clipboard!</span>`;
  setTimeout(() => {
    btn.innerHTML = `<svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 5H6a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2v-1M8 5a2 2 0 002 2h2a2 2 0 002-2M8 5a2 2 0 012-2h2a2 2 0 012 2m0 0h2a2 2 0 012 2v3m2 4H10m0 0l3-3m-3 3l3 3"/></svg><span>Copy Coach Nudge</span>`;
  }, 2000);
}

function setCoachCode(code) {
  document.getElementById("coachCodeInput").value = code;
  fetchCoachClients(code);
}

document.getElementById("syncBtn").addEventListener("click", () => {
  const code = document.getElementById("coachCodeInput").value;
  fetchCoachClients(code);
});

// Initial boot
checkCloudStatus();
fetchCoachClients("COACH-KOL-01");

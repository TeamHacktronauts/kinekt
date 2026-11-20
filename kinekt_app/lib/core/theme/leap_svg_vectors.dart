import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Central SVG Vector Asset Library for Leap Fitness / Home Workout App
/// strictly compliant with: "For Images, only use svg vectors."
class LeapSvgVectors {
  // -------------------------------------------------------------
  // 1. ICONS & BADGES
  // -------------------------------------------------------------

  /// Streak Flame Icon (Header)
  static const String flameSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="28" height="28">
  <defs>
    <linearGradient id="flameGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#FF5252" />
      <stop offset="60%" stop-color="#FF3D00" />
      <stop offset="100%" stop-color="#E53935" />
    </linearGradient>
  </defs>
  <path fill="url(#flameGrad)" d="M25.5 3C25.5 3 29.8 11.2 26 16.5C22.2 21.8 17.5 18.2 14.5 24C11.5 29.8 13.5 37 19.5 41C25.5 45 34.5 42.5 38.5 35.5C42.5 28.5 39 19.5 33.5 15.5C33.5 15.5 34.8 20 32.5 21.5C30.2 23 27.5 19.5 28.5 14C29.5 8.5 25.5 3 25.5 3Z" />
  <path fill="#FFAB91" opacity="0.6" d="M24 23C24 23 27 28 25 32C23 36 19.5 35 21 39C22.5 42 27 42 29 38C31 34 29 30 26.5 27.5C26.5 27.5 27.5 29.5 26.5 30.5C25.5 31.5 24.5 29.5 25 26.5C25.5 23.5 24 23 24 23Z" />
</svg>
''';

  /// Crown Icon for PRO badge
  static const String crownSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="16" height="16">
  <path fill="#924A00" d="M3 18h18v2H3v-2zm2-2l2-10 5 6 5-6 2 10H5z" />
</svg>
''';

  /// Google 'G' Logo (for Backup & Restore)
  static const String googleSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="22" height="22">
  <path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>
  <path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>
  <path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.55 10.79l7.98-6.2z"/>
  <path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>
</svg>
''';

  /// Glassmorphism 3D Pencil/Note card icon (Screenshot 14)
  static const String glassPencilSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120" width="80" height="80">
  <defs>
    <linearGradient id="glassGrad1" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.45" />
      <stop offset="100%" stop-color="#FFFFFF" stop-opacity="0.1" />
    </linearGradient>
    <linearGradient id="glassGrad2" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.75" />
      <stop offset="100%" stop-color="#FFFFFF" stop-opacity="0.3" />
    </linearGradient>
  </defs>
  <!-- Back square tilted -->
  <rect x="25" y="15" width="70" height="70" rx="18" fill="url(#glassGrad1)" transform="rotate(10 60 50)" stroke="#FFFFFF" stroke-opacity="0.5" stroke-width="2"/>
  <!-- Front square -->
  <rect x="22" y="24" width="74" height="74" rx="20" fill="url(#glassGrad2)" stroke="#FFFFFF" stroke-opacity="0.8" stroke-width="2.5"/>
  <!-- Pencil Glyph -->
  <path d="M72 40L79 47L52 74L45 74L45 67L72 40Z" fill="#FFFFFF" />
  <path d="M75 37L78 34C79.5 32.5 82 32.5 83.5 34L85 35.5C86.5 37 86.5 39.5 85 41L82 44L75 37Z" fill="#FFFFFF" />
  <circle cx="43" cy="76" r="2" fill="#FFFFFF" />
</svg>
''';

  // -------------------------------------------------------------
  // 2. COACH & TRAINER AVATARS (Vector Illustrations)
  // -------------------------------------------------------------

  /// Male Athletic Trainer with Clipboard (Screenshot 1 quote card)
  static const String trainerMaleAvatarSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120" width="46" height="46">
  <defs>
    <radialGradient id="bgGlow" cx="50%" cy="40%" r="55%">
      <stop offset="0%" stop-color="#E2E8F0" />
      <stop offset="100%" stop-color="#CBD5E1" />
    </radialGradient>
  </defs>
  <circle cx="60" cy="60" r="58" fill="url(#bgGlow)" stroke="#FFFFFF" stroke-width="3"/>
  <!-- Torso & White athletic tank top -->
  <path d="M30 115 C30 85, 42 78, 50 78 L70 78 C78 78, 90 85, 90 115 Z" fill="#F8FAFC" />
  <!-- Muscular neck and shoulders -->
  <path d="M48 55 L48 78 L72 78 L72 55 Z" fill="#E6A888" />
  <path d="M36 78 C32 86, 30 100, 30 115 L46 115 L46 86 Z" fill="#E6A888" />
  <path d="M84 78 C88 86, 90 100, 90 115 L74 115 L74 86 Z" fill="#E6A888" />
  <!-- Tank top straps -->
  <path d="M46 78 L53 78 L51 96 L42 96 Z" fill="#FFFFFF" />
  <path d="M74 78 L67 78 L69 96 L78 96 Z" fill="#FFFFFF" />
  <!-- Head & Hair -->
  <path d="M46 36 C46 22, 74 22, 74 36 C74 46, 70 58, 60 58 C50 58, 46 46, 46 36 Z" fill="#F0B598" />
  <!-- Hair short dark brown -->
  <path d="M44 32 C44 20, 52 14, 60 14 C68 14, 76 20, 76 32 C74 28, 68 25, 60 25 C52 25, 46 28, 44 32 Z" fill="#3E2723" />
  <!-- Clipboard held -->
  <rect x="52" y="88" width="28" height="30" rx="3" fill="#8D6E63" stroke="#5D4037" stroke-width="1.5"/>
  <rect x="55" y="92" width="22" height="26" fill="#FFFFFF" rx="1"/>
  <rect x="58" y="86" width="16" height="5" rx="2" fill="#78909C"/>
</svg>
''';

  /// Female Trainer with Tablet (Screenshot 13 Custom Workout empty state)
  static const String trainerFemaleAvatarSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 160" width="130" height="130">
  <defs>
    <radialGradient id="fTrainerBg" cx="50%" cy="45%" r="55%">
      <stop offset="0%" stop-color="#F1F5F9" />
      <stop offset="100%" stop-color="#E2E8F0" />
    </radialGradient>
  </defs>
  <circle cx="80" cy="80" r="76" fill="url(#fTrainerBg)" stroke="#FFFFFF" stroke-width="4"/>
  <!-- Long flowing brunette hair back -->
  <path d="M52 50 C45 75, 46 110, 52 125 C58 115, 60 90, 60 70 Z" fill="#4E342E" />
  <path d="M108 50 C115 75, 114 110, 108 125 C102 115, 100 90, 100 70 Z" fill="#4E342E" />
  <!-- Female athletic shoulders & white crop sports top -->
  <path d="M42 155 C42 120, 58 108, 68 108 L92 108 C102 108, 118 120, 118 155 Z" fill="#F8FAFC" />
  <!-- Skin neck & shoulders -->
  <path d="M68 76 L68 108 L92 108 L92 76 Z" fill="#EDB093" />
  <!-- Clavicle & bare midriff -->
  <path d="M54 108 L66 108 L63 125 L50 125 Z" fill="#EDB093" />
  <path d="M106 108 L94 108 L97 125 L110 125 Z" fill="#EDB093" />
  <!-- Head & smiling face -->
  <path d="M62 52 C62 36, 98 36, 98 52 C98 66, 92 80, 80 80 C68 80, 62 66, 62 52 Z" fill="#F5C0A7" />
  <!-- Brunette styled hair front -->
  <path d="M60 48 C60 28, 70 24, 80 24 C90 24, 100 28, 100 48 C96 40, 88 36, 80 36 C72 36, 64 40, 60 48 Z" fill="#5D4037" />
  <!-- Smile -->
  <path d="M74 68 Q80 74 86 68" stroke="#D87A65" stroke-width="2.2" fill="none" stroke-linecap="round"/>
  <!-- Tablet held in hands -->
  <rect x="70" y="118" width="48" height="32" rx="4" fill="#374151" stroke="#111827" stroke-width="2" transform="rotate(-12 94 134)"/>
  <rect x="73" y="121" width="42" height="26" rx="2" fill="#0066FF" transform="rotate(-12 94 134)" opacity="0.85"/>
</svg>
''';

  // -------------------------------------------------------------
  // 3. FEATURED CHALLENGE & HERO BANNERS
  // -------------------------------------------------------------

  /// 28 Days Full Body Challenge Woman Illustration (Screenshot 1)
  static const String challengeWomanSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 220" width="130" height="180">
  <!-- Subtle decorative tech polygons -->
  <polygon points="120,20 150,40 140,80 110,60" fill="#FFFFFF" opacity="0.08" />
  <polygon points="10,120 40,140 30,180 0,160" fill="#FFFFFF" opacity="0.06" />
  <!-- Athletic woman standing confident in slate blue sports bra -->
  <!-- Legs & hips in slate tights -->
  <path d="M64 140 L60 215 L74 215 L78 155 L82 155 L86 215 L100 215 L96 140 Z" fill="#2E4057" />
  <!-- Toned midriff -->
  <path d="M66 112 L64 140 L96 140 L94 112 Z" fill="#F5BA9E" />
  <!-- Abdominal definition subtle line -->
  <line x1="80" y1="116" x2="80" y2="135" stroke="#E69C7B" stroke-width="1.8" stroke-linecap="round"/>
  <!-- Sports Bra in slate-grey blue -->
  <path d="M63 86 C63 86, 70 82, 80 82 C90 82, 97 86, 97 86 L95 114 L65 114 Z" fill="#607D8B" />
  <!-- Straps -->
  <path d="M68 68 L74 68 L72 86 L66 86 Z" fill="#607D8B" />
  <path d="M92 68 L86 68 L88 86 L94 86 Z" fill="#607D8B" />
  <!-- Toned arms & neck -->
  <path d="M72 52 L72 70 L88 70 L88 52 Z" fill="#EDB093" />
  <path d="M63 86 L50 135 L58 138 L70 96 Z" fill="#EDB093" />
  <path d="M97 86 L110 135 L102 138 L90 96 Z" fill="#EDB093" />
  <!-- Head & Hair -->
  <path d="M70 32 C70 18, 90 18, 90 32 C90 44, 86 54, 80 54 C74 54, 70 44, 70 32 Z" fill="#F5C0A7" />
  <!-- Ponytail hair -->
  <path d="M68 28 C68 12, 82 8, 92 14 C96 22, 96 36, 92 42 C88 32, 80 26, 70 28 Z" fill="#3E2723" />
  <path d="M92 20 C104 22, 114 36, 112 55 C108 50, 102 44, 94 36 Z" fill="#3E2723" />
</svg>
''';

  /// Height Increase Banner Vector (Screenshot 14)
  static const String heightIncreaseSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 180 180" width="140" height="140">
  <!-- Man and woman reaching both arms up towards sky -->
  <!-- Male figure left -->
  <path d="M52 100 L48 175 L60 175 L64 125 L68 125 L72 175 L84 175 L80 100 Z" fill="#1E293B" />
  <path d="M52 70 L52 102 L80 102 L80 70 Z" fill="#94A3B8" />
  <!-- Man arms straight up in stretch -->
  <path d="M48 72 L36 25 L45 22 L55 65 Z" fill="#EDB093" />
  <path d="M84 72 L96 25 L87 22 L77 65 Z" fill="#EDB093" />
  <circle cx="66" cy="46" r="10" fill="#EDB093" />
  <path d="M57 44 C57 36, 75 36, 75 44 Z" fill="#475569" />

  <!-- Female figure right -->
  <path d="M112 108 L108 175 L118 175 L122 132 L124 132 L128 175 L138 175 L134 108 Z" fill="#64748B" />
  <path d="M112 80 L112 108 L134 108 L134 80 Z" fill="#93C5FD" />
  <!-- Female arms straight up in stretch -->
  <path d="M110 82 L100 30 L108 27 L117 76 Z" fill="#F5C0A7" />
  <path d="M136 82 L146 30 L138 27 L129 76 Z" fill="#F5C0A7" />
  <circle cx="123" cy="56" r="9" fill="#F5C0A7" />
  <path d="M115 54 C115 46, 131 46, 131 54 Z" fill="#92400E" />
</svg>
''';

  /// "Only 4 Moves for Abs" Discover Hero Vector (Screenshot 9)
  static const String moves4AbsHeroSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 180" width="340" height="180">
  <defs>
    <linearGradient id="heroBgGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#1E293B" />
      <stop offset="100%" stop-color="#0F172A" />
    </linearGradient>
    <linearGradient id="windowSun" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.12" />
      <stop offset="100%" stop-color="#FFFFFF" stop-opacity="0.0" />
    </linearGradient>
  </defs>
  <!-- Loft gym background -->
  <rect width="340" height="180" fill="url(#heroBgGrad)" rx="16"/>
  <!-- Studio window panes -->
  <line x1="140" y1="0" x2="140" y2="180" stroke="#334155" stroke-width="2"/>
  <line x1="200" y1="0" x2="200" y2="180" stroke="#334155" stroke-width="2"/>
  <line x1="260" y1="0" x2="260" y2="180" stroke="#334155" stroke-width="2"/>
  <line x1="100" y1="60" x2="340" y2="60" stroke="#334155" stroke-width="2"/>
  <line x1="100" y1="120" x2="340" y2="120" stroke="#334155" stroke-width="2"/>
  <!-- Wooden floor line -->
  <rect x="0" y="145" width="340" height="35" fill="#1C1917" />
  <!-- Athletic man doing mountain climber pose -->
  <!-- Hands planted on ground -->
  <line x1="225" y1="85" x2="235" y2="145" stroke="#E29D7D" stroke-width="8" stroke-linecap="round"/>
  <line x1="240" y1="85" x2="250" y2="145" stroke="#E29D7D" stroke-width="8" stroke-linecap="round"/>
  <!-- Head -->
  <circle cx="265" cy="72" r="14" fill="#E29D7D" />
  <path d="M260 62 C260 55, 276 55, 276 65 Z" fill="#334155" />
  <!-- Torso in grey shirt -->
  <path d="M175 90 L235 80 L230 105 L170 108 Z" fill="#64748B" />
  <!-- Tucked knee (mountain climber driving forward) -->
  <path d="M170 108 L195 125 L165 145" stroke="#334155" stroke-width="12" stroke-linecap="round" stroke-linejoin="round" fill="none"/>
  <!-- Back extended leg -->
  <path d="M175 90 L125 105 L95 145" stroke="#1E293B" stroke-width="12" stroke-linecap="round" stroke-linejoin="round" fill="none"/>
  <!-- Running shoes -->
  <rect x="88" y="142" width="16" height="8" rx="3" fill="#0066FF"/>
</svg>
''';

  /// "Stay Active, Stay in Shape" Couple Banner (Screenshot 9)
  static const String stayActiveCoupleSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 160" width="340" height="160">
  <defs>
    <linearGradient id="stayActiveGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#334155" />
      <stop offset="100%" stop-color="#1E293B" />
    </linearGradient>
  </defs>
  <rect width="340" height="160" fill="url(#stayActiveGrad)" rx="16"/>
  <!-- Couple smiling with rolled mats -->
  <!-- Man in green/grey tank top -->
  <path d="M185 85 L180 160 L220 160 L215 85 Z" fill="#E2E8F0" />
  <circle cx="200" cy="55" r="14" fill="#EDB093" />
  <path d="M192 45 C192 38, 208 38, 208 45 Z" fill="#475569" />
  <!-- Rolled black yoga mat under arm -->
  <rect x="155" y="115" width="22" height="45" rx="10" fill="#0F172A" transform="rotate(30 166 137)"/>

  <!-- Woman in black sports top -->
  <path d="M235 95 L230 160 L265 160 L260 95 Z" fill="#0F172A" />
  <circle cx="248" cy="65" r="12" fill="#F5C0A7" />
  <path d="M238 58 C238 48, 258 48, 258 58 Z" fill="#5D4037" />
  <!-- Rolled mat -->
  <rect x="255" y="115" width="20" height="45" rx="10" fill="#0066FF" transform="rotate(-30 265 137)"/>
</svg>
''';

  // -------------------------------------------------------------
  // 4. LEAP FITNESS EXERCISE ILLUSTRATIONS (Flat Vector Style)
  // -------------------------------------------------------------

  /// Jumping Jacks - Ready / Standing Start Position (Screenshot 4)
  static const String jumpingJacksStandingSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 240" width="160" height="192">
  <!-- Floor shadow -->
  <ellipse cx="100" cy="225" rx="35" ry="7" fill="#E2E8F0" />
  <!-- Sneakers (dark grey with white rim) -->
  <ellipse cx="88" cy="220" rx="9" ry="5" fill="#4B5563" />
  <ellipse cx="112" cy="220" rx="9" ry="5" fill="#4B5563" />
  <!-- Legs straight down together -->
  <line x1="88" y1="150" x2="88" y2="218" stroke="#EDB093" stroke-width="13" stroke-linecap="round"/>
  <line x1="112" y1="150" x2="112" y2="218" stroke="#EDB093" stroke-width="13" stroke-linecap="round"/>
  <!-- Black compression shorts -->
  <path d="M80 135 L80 170 L98 170 L98 140 L102 140 L102 170 L120 170 L120 135 Z" fill="#1F2937" />
  <!-- Blue Tank Top Torso -->
  <path d="M82 78 L80 138 L120 138 L118 78 Z" fill="#38A3DC" />
  <!-- Tank top shoulder straps -->
  <rect x="85" y="65" width="8" height="15" fill="#38A3DC" rx="3"/>
  <rect x="107" y="65" width="8" height="15" fill="#38A3DC" rx="3"/>
  <!-- Arms at sides -->
  <line x1="80" y1="78" x2="72" y2="145" stroke="#EDB093" stroke-width="10" stroke-linecap="round"/>
  <line x1="120" y1="78" x2="128" y2="145" stroke="#EDB093" stroke-width="10" stroke-linecap="round"/>
  <!-- Neck & Head -->
  <rect x="94" y="55" width="12" height="12" fill="#EDB093" rx="4"/>
  <circle cx="100" cy="42" r="14" fill="#F0B8A0" />
  <!-- Short grey/brown hair -->
  <path d="M88 40 C88 28, 112 28, 112 40 C110 32, 104 30, 100 30 C96 30, 90 32, 88 40 Z" fill="#6B7280" />
</svg>
''';

  /// Jumping Jacks - Mid-air Jump Arms & Legs Spread Wide (Screenshot 3)
  static const String jumpingJacksJumpingSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 240" width="180" height="180">
  <!-- Floor shadow below floating figure -->
  <ellipse cx="120" cy="225" rx="30" ry="6" fill="#E2E8F0" />
  <!-- Sneakers floating -->
  <ellipse cx="80" cy="205" rx="9" ry="5" fill="#4B5563" />
  <ellipse cx="160" cy="205" rx="9" ry="5" fill="#4B5563" />
  <!-- Legs spread in inverted V -->
  <line x1="110" y1="135" x2="80" y2="202" stroke="#EDB093" stroke-width="13" stroke-linecap="round"/>
  <line x1="130" y1="135" x2="160" y2="202" stroke="#EDB093" stroke-width="13" stroke-linecap="round"/>
  <!-- Black athletic shorts -->
  <path d="M100 125 L88 158 L106 162 L118 135 L122 135 L134 162 L152 158 L140 125 Z" fill="#1F2937" />
  <!-- Blue Tank Top Torso -->
  <path d="M102 75 L102 130 L138 130 L138 75 Z" fill="#38A3DC" />
  <!-- Arms outstretched horizontally / overhead -->
  <line x1="102" y1="78" x2="40" y2="72" stroke="#EDB093" stroke-width="10" stroke-linecap="round"/>
  <line x1="138" y1="78" x2="200" y2="72" stroke="#EDB093" stroke-width="10" stroke-linecap="round"/>
  <!-- Head & Neck -->
  <rect x="114" y="58" width="12" height="12" fill="#EDB093" rx="4"/>
  <circle cx="120" cy="45" r="14" fill="#F0B8A0" />
  <path d="M108 43 C108 30, 132 30, 132 43 C130 35, 124 33, 120 33 C116 33, 110 35, 108 43 Z" fill="#6B7280" />
</svg>
''';

  /// Abdominal Crunches on Blue Yoga Mat (Screenshot 2)
  static const String abdominalCrunchesSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 180" width="280" height="150">
  <!-- Light cyan workout mat -->
  <rect x="20" y="140" width="280" height="18" rx="4" fill="#D3EEF9" stroke="#BCE3F5" stroke-width="1.5"/>
  <!-- Sneakers on mat -->
  <ellipse cx="240" cy="144" rx="14" ry="7" fill="#4B5563" />
  <!-- Lower legs & knees bent upward -->
  <line x1="240" y1="144" x2="205" y2="95" stroke="#F0B8A0" stroke-width="15" stroke-linecap="round"/>
  <!-- Thighs in dark shorts -->
  <line x1="205" y1="95" x2="160" y2="142" stroke="#1F2937" stroke-width="20" stroke-linecap="round"/>
  <!-- Torso curling up in cyan blue tank top -->
  <path d="M160 142 L105 125 L108 95 L155 125 Z" fill="#38A3DC" />
  <!-- Bare upper back & arms reaching forward/up -->
  <line x1="110" y1="110" x2="155" y2="45" stroke="#F0B8A0" stroke-width="11" stroke-linecap="round"/>
  <!-- Neck and head looking forward -->
  <circle cx="85" cy="115" r="16" fill="#F0B8A0" />
  <!-- Hair -->
  <path d="M72 118 C70 102, 86 100, 95 106 Z" fill="#6B7280" />
</svg>
''';

  /// Wall Push-Ups Vector (Screenshot 12)
  static const String wallPushUpsSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 120" width="60" height="60">
  <!-- Vertical wall guide line -->
  <line x1="78" y1="10" x2="78" y2="110" stroke="#CBD5E1" stroke-width="2" stroke-dasharray="3,3"/>
  <!-- Standing tilted at angle -->
  <circle cx="42" cy="22" r="7" fill="#F0B8A0"/>
  <path d="M40 20 C40 14, 48 14, 48 20 Z" fill="#6B7280"/>
  <!-- Torso cyan tank top -->
  <line x1="42" y1="28" x2="42" y2="60" stroke="#38A3DC" stroke-width="10" stroke-linecap="round"/>
  <!-- Arms pushing wall -->
  <line x1="42" y1="36" x2="76" y2="36" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round"/>
  <!-- Shorts -->
  <line x1="42" y1="60" x2="42" y2="76" stroke="#1F2937" stroke-width="9" stroke-linecap="round"/>
  <!-- Legs tilted back -->
  <line x1="42" y1="76" x2="42" y2="105" stroke="#F0B8A0" stroke-width="6" stroke-linecap="round"/>
  <ellipse cx="42" cy="107" rx="5" ry="3" fill="#4B5563"/>
</svg>
''';

  /// Punches Vector (Screenshot 12)
  static const String punchesSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 120" width="60" height="60">
  <!-- Boxer athletic stance -->
  <circle cx="48" cy="22" r="7" fill="#F0B8A0"/>
  <path d="M44 20 C44 14, 54 14, 54 20 Z" fill="#6B7280"/>
  <!-- Torso -->
  <path d="M44 30 L54 30 L52 62 L42 62 Z" fill="#38A3DC"/>
  <!-- Punching arm forward -->
  <line x1="48" y1="36" x2="74" y2="34" stroke="#F0B8A0" stroke-width="6" stroke-linecap="round"/>
  <!-- Guarding arm -->
  <line x1="44" y1="38" x2="36" y2="46" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round"/>
  <!-- Shorts -->
  <path d="M40 62 L54 62 L56 78 L38 78 Z" fill="#1F2937"/>
  <!-- Legs in boxing split -->
  <line x1="42" y1="78" x2="35" y2="106" stroke="#F0B8A0" stroke-width="6" stroke-linecap="round"/>
  <line x1="52" y1="78" x2="60" y2="106" stroke="#F0B8A0" stroke-width="6" stroke-linecap="round"/>
  <ellipse cx="34" cy="108" rx="5" ry="3" fill="#4B5563"/>
  <ellipse cx="61" cy="108" rx="5" ry="3" fill="#4B5563"/>
</svg>
''';

  /// Side Arm Raise Vector (Screenshot 12)
  static const String sideArmRaiseSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 120" width="60" height="60">
  <!-- Standing figure with lateral arms raised -->
  <circle cx="50" cy="20" r="7" fill="#F0B8A0"/>
  <!-- Torso cyan -->
  <rect x="44" y="28" width="12" height="34" rx="2" fill="#38A3DC"/>
  <!-- Arms horizontal -->
  <line x1="44" y1="35" x2="18" y2="35" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round"/>
  <line x1="56" y1="35" x2="82" y2="35" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round"/>
  <!-- Shorts -->
  <rect x="43" y="62" width="14" height="16" fill="#1F2937"/>
  <!-- Legs -->
  <line x1="46" y1="78" x2="46" y2="106" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round"/>
  <line x1="54" y1="78" x2="54" y2="106" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round"/>
  <ellipse cx="46" cy="108" rx="4" ry="2" fill="#4B5563"/>
  <ellipse cx="54" cy="108" rx="4" ry="2" fill="#4B5563"/>
</svg>
''';

  /// Shoulder Stretch Vector (Screenshot 12)
  static const String shoulderStretchSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 120" width="60" height="60">
  <circle cx="50" cy="20" r="7" fill="#F0B8A0"/>
  <rect x="44" y="28" width="12" height="34" rx="2" fill="#38A3DC"/>
  <!-- Cross body shoulder stretch arm -->
  <line x1="54" y1="36" x2="24" y2="36" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round"/>
  <!-- Supporting arm pulling elbow -->
  <line x1="32" y1="46" x2="34" y2="30" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round"/>
  <rect x="43" y="62" width="14" height="16" fill="#1F2937"/>
  <line x1="46" y1="78" x2="46" y2="106" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round"/>
  <line x1="54" y1="78" x2="54" y2="106" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round"/>
  <ellipse cx="46" cy="108" rx="4" ry="2" fill="#4B5563"/>
  <ellipse cx="54" cy="108" rx="4" ry="2" fill="#4B5563"/>
</svg>
''';

  /// Lying Butterfly Stretch Vector (Screenshot 12)
  static const String lyingButterflyStretchSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 120" width="60" height="60">
  <!-- Lying on cyan mat -->
  <rect x="10" y="45" width="80" height="45" rx="3" fill="#D3EEF9"/>
  <!-- Figure lying supine, knees flared outward in butterfly -->
  <circle cx="50" cy="28" r="6" fill="#F0B8A0"/>
  <line x1="50" y1="35" x2="50" y2="65" stroke="#38A3DC" stroke-width="8" stroke-linecap="round"/>
  <!-- Shorts -->
  <ellipse cx="50" cy="70" rx="8" ry="6" fill="#1F2937"/>
  <!-- Butterfly bent knees flared outward -->
  <path d="M44 70 L26 80 L50 88 L74 80 L56 70" stroke="#F0B8A0" stroke-width="5" stroke-linecap="round" fill="none"/>
</svg>
''';

  /// Child's Pose / Back Stretching (Screenshot 11)
  static const String childPoseSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 180 120" width="120" height="80">
  <rect x="10" y="90" width="160" height="12" rx="3" fill="#E2E8F0"/>
  <!-- Woman kneeling resting chest on thighs, pink sports top -->
  <ellipse cx="140" cy="85" rx="14" ry="10" fill="#64748B" />
  <path d="M135 85 C120 60, 80 65, 55 85" stroke="#EC4899" stroke-width="16" stroke-linecap="round" fill="none"/>
  <!-- Head on ground -->
  <circle cx="45" cy="85" r="9" fill="#F5C0A7"/>
  <!-- Arms extended forward along floor -->
  <line x1="60" y1="85" x2="25" y2="88" stroke="#F5C0A7" stroke-width="6" stroke-linecap="round"/>
</svg>
''';

  /// Full Body Stretch / Runner's Lunge (Screenshot 11)
  static const String runnerLungeStretchSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 180 120" width="120" height="80">
  <!-- Outdoor concrete steps -->
  <rect x="10" y="95" width="160" height="15" rx="2" fill="#CBD5E1"/>
  <!-- Man deep lunge stretch in blue navy shirt -->
  <circle cx="95" cy="40" r="9" fill="#EDB093"/>
  <line x1="95" y1="48" x2="90" y2="78" stroke="#1E3A8A" stroke-width="12" stroke-linecap="round"/>
  <!-- Bent forward leg -->
  <path d="M88 78 L65 78 L60 98" stroke="#1F2937" stroke-width="9" stroke-linecap="round" fill="none"/>
  <!-- Extended straight back leg -->
  <line x1="88" y1="78" x2="140" y2="98" stroke="#1F2937" stroke-width="8" stroke-linecap="round"/>
</svg>
''';

  /// Bodyweight Squat at 90° Depth (Reference HTML Hero)
  static const String bodyweightSquatSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 240" width="280" height="210">
  <defs>
    <linearGradient id="squatBgGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#F1F5F9"/>
      <stop offset="100%" stop-color="#E2E8F0"/>
    </linearGradient>
  </defs>
  <!-- Minimal studio floor shadow -->
  <ellipse cx="160" cy="215" rx="70" ry="12" fill="#CBD5E1" opacity="0.6"/>
  <!-- Shoes planted firmly on floor -->
  <ellipse cx="115" cy="210" rx="14" ry="7" fill="#334155"/>
  <ellipse cx="205" cy="210" rx="14" ry="7" fill="#334155"/>
  <!-- Lower legs / shins vertical / slight forward angle -->
  <line x1="115" y1="210" x2="115" y2="155" stroke="#EDB093" stroke-width="16" stroke-linecap="round"/>
  <line x1="205" y1="210" x2="205" y2="155" stroke="#EDB093" stroke-width="16" stroke-linecap="round"/>
  <!-- Thighs horizontal at 90-degree parallel squat depth -->
  <line x1="115" y1="155" x2="155" y2="155" stroke="#0056F6" stroke-width="22" stroke-linecap="round"/>
  <line x1="205" y1="155" x2="165" y2="155" stroke="#0056F6" stroke-width="22" stroke-linecap="round"/>
  <!-- Dark athletic compression shorts -->
  <path d="M140 142 L180 142 L172 170 L148 170 Z" fill="#1E293B"/>
  <!-- Torso at 45-degree upright hinge in cobalt athletic top -->
  <path d="M150 145 L170 145 L180 85 L140 85 Z" fill="#0056F6"/>
  <!-- Arms extended forward for counter-balance -->
  <line x1="145" y1="92" x2="90" y2="92" stroke="#EDB093" stroke-width="11" stroke-linecap="round"/>
  <line x1="175" y1="92" x2="230" y2="92" stroke="#EDB093" stroke-width="11" stroke-linecap="round"/>
  <!-- Neck and head looking straight ahead with proud chest -->
  <rect x="154" y="70" width="12" height="15" fill="#EDB093" rx="4"/>
  <circle cx="160" cy="55" r="16" fill="#F0B8A0"/>
  <!-- Athletic hair -->
  <path d="M146 52 C146 36, 174 36, 174 52 C170 42, 150 42, 146 52 Z" fill="#334155"/>
  <!-- Biomechanical angle guide arcs (90-deg knee flexion hint) -->
  <path d="M 115 175 A 20 20 0 0 1 135 155" fill="none" stroke="#00E5FF" stroke-width="3" stroke-linecap="round"/>
  <circle cx="115" cy="155" r="4" fill="#00E5FF"/>
  <circle cx="205" cy="155" r="4" fill="#00E5FF"/>
</svg>
''';

  // -------------------------------------------------------------
  // 5. ANATOMICAL MUSCLE DIAGRAMS (Screenshot 5 & Reference HTML)
  // -------------------------------------------------------------

  /// Anatomical Vector Body Heatmap - Anterior / Front View (Reference HTML)
  static const String squatAnteriorHeatmapSvg = '''
<svg viewBox="0 0 120 260" xmlns="http://www.w3.org/2000/svg" fill="none">
  <!-- Neutral Body Baseline (Grey) -->
  <ellipse cx="60" cy="20" rx="11" ry="14" fill="#D9DADF"/>
  <rect x="56" y="34" width="8" height="8" rx="2" fill="#D9DADF"/>
  <!-- Torso & Chest Neutral -->
  <path d="M42 42 C45 42, 75 42, 78 42 L84 80 L76 115 L44 115 L36 80 Z" fill="#E2E2E7"/>
  <path d="M46 44 L74 44 L70 66 L50 66 Z" fill="#D9DADF"/>
  <!-- Arms Neutral -->
  <path d="M36 44 L26 78 L20 120 L27 122 L34 84 L40 50 Z" fill="#D9DADF"/>
  <path d="M84 44 L94 78 L100 120 L93 122 L86 84 L80 50 Z" fill="#D9DADF"/>
  <!-- Pelvis -->
  <path d="M44 115 L76 115 L80 134 L40 134 Z" fill="#D9DADF"/>
  <!-- TARGETED MUSCLE: Quadriceps (Highlighted Cobalt #0056F6) -->
  <path d="M40 136 C42 136, 56 138, 57 155 C58 172, 55 195, 52 198 C48 198, 42 185, 38 165 C36 148, 38 138, 40 136 Z" fill="#0056F6"/>
  <path d="M80 136 C78 136, 64 138, 63 155 C62 172, 65 195, 68 198 C72 198, 78 185, 82 165 C84 148, 82 138, 80 136 Z" fill="#0056F6"/>
  <!-- Knees -->
  <circle cx="50" cy="203" r="5" fill="#D9DADF"/>
  <circle cx="70" cy="203" r="5" fill="#D9DADF"/>
  <!-- Secondary Target: Shin / Calves Front (Tinted #B6C4FF) -->
  <path d="M46 210 L54 210 L52 245 L46 245 Z" fill="#B6C4FF"/>
  <path d="M66 210 L74 210 L74 245 L68 245 Z" fill="#B6C4FF"/>
  <!-- Feet -->
  <ellipse cx="49" cy="252" rx="7" ry="4" fill="#D9DADF"/>
  <ellipse cx="71" cy="252" rx="7" ry="4" fill="#D9DADF"/>
</svg>
''';

  /// Anatomical Vector Body Heatmap - Posterior / Back View (Reference HTML)
  static const String squatPosteriorHeatmapSvg = '''
<svg viewBox="0 0 120 260" xmlns="http://www.w3.org/2000/svg" fill="none">
  <!-- Head & Neck Rear -->
  <ellipse cx="60" cy="20" rx="11" ry="14" fill="#D9DADF"/>
  <rect x="56" y="34" width="8" height="8" rx="2" fill="#D9DADF"/>
  <!-- Upper Back / Traps / Lats Neutral -->
  <path d="M42 42 C45 42, 75 42, 78 42 L84 80 L76 115 L44 115 L36 80 Z" fill="#E2E2E7"/>
  <path d="M48 46 L72 46 L76 74 L44 74 Z" fill="#D9DADF"/>
  <!-- Arms Neutral Rear -->
  <path d="M36 44 L26 78 L20 120 L27 122 L34 84 L40 50 Z" fill="#D9DADF"/>
  <path d="M84 44 L94 78 L100 120 L93 122 L86 84 L80 50 Z" fill="#D9DADF"/>
  <!-- TARGETED MUSCLE: Gluteus Maximus (Highlighted Cobalt #0056F6) -->
  <path d="M42 116 C50 114, 58 116, 59 135 C59 146, 52 153, 42 153 C38 144, 38 126, 42 116 Z" fill="#0056F6"/>
  <path d="M78 116 C70 114, 62 116, 61 135 C61 146, 68 153, 78 153 C82 144, 82 126, 78 116 Z" fill="#0056F6"/>
  <!-- Secondary Target: Hamstrings (Tinted #B6C4FF) -->
  <path d="M41 156 L57 156 L53 196 L43 196 Z" fill="#B6C4FF"/>
  <path d="M79 156 L63 156 L67 196 L77 196 Z" fill="#B6C4FF"/>
  <!-- Knee back -->
  <rect x="44" y="199" width="10" height="6" rx="2" fill="#D9DADF"/>
  <rect x="66" y="199" width="10" height="6" rx="2" fill="#D9DADF"/>
  <!-- Secondary Target: Calves Posterior (#B6C4FF) -->
  <path d="M44 207 C48 207, 54 212, 53 232 C52 245, 48 246, 46 246 C44 235, 43 216, 44 207 Z" fill="#B6C4FF"/>
  <path d="M76 207 C72 207, 66 212, 67 232 C68 245, 72 246, 74 246 C76 235, 77 216, 76 207 Z" fill="#B6C4FF"/>
  <!-- Heels -->
  <ellipse cx="49" cy="252" rx="6" ry="4" fill="#D9DADF"/>
  <ellipse cx="71" cy="252" rx="6" ry="4" fill="#D9DADF"/>
</svg>
''';

  /// Anatomical Muscle Diagram (Front & Back Views with Royal Blue highlights)
  static const String anatomicalMuscleMapSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 340" width="280" height="298">
  <defs>
    <!-- Highlight blue color for targeted active muscles -->
    <linearGradient id="activeMuscle" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#2F80ED" />
      <stop offset="100%" stop-color="#1E60FF" />
    </linearGradient>
  </defs>

  <!-- ==================== FRONT VIEW (LEFT) ==================== -->
  <g transform="translate(10, 10)">
    <!-- Head outline -->
    <ellipse cx="75" cy="24" rx="11" ry="14" fill="#D1D5DB" />
    <!-- Neck -->
    <rect x="71" y="36" width="8" height="10" fill="#E5E7EB" />
    
    <!-- Chest / Pectorals (HIGHLIGHTED BLUE) -->
    <path d="M56 46 C64 45, 73 48, 73 60 C65 62, 54 58, 56 46 Z" fill="url(#activeMuscle)" />
    <path d="M94 46 C86 45, 77 48, 77 60 C85 62, 96 58, 94 46 Z" fill="url(#activeMuscle)" />

    <!-- Shoulders / Deltoids (HIGHLIGHTED BLUE) -->
    <ellipse cx="46" cy="50" rx="9" ry="12" fill="url(#activeMuscle)" transform="rotate(-15 46 50)"/>
    <ellipse cx="104" cy="50" rx="9" ry="12" fill="url(#activeMuscle)" transform="rotate(15 104 50)"/>

    <!-- Biceps / Forearms (Neutral silver) -->
    <ellipse cx="38" cy="74" rx="6" ry="12" fill="#E5E7EB" />
    <ellipse cx="112" cy="74" rx="6" ry="12" fill="#E5E7EB" />
    <ellipse cx="30" cy="100" rx="5" ry="14" fill="#D1D5DB" />
    <ellipse cx="120" cy="100" rx="5" ry="14" fill="#D1D5DB" />
    <!-- Hands -->
    <ellipse cx="25" cy="120" rx="4" ry="6" fill="#D1D5DB" />
    <ellipse cx="125" cy="120" rx="4" ry="6" fill="#D1D5DB" />

    <!-- Abdominals (6 pack grid - Neutral silver) -->
    <rect x="68" y="62" width="6" height="7" rx="2" fill="#CBD5E1"/>
    <rect x="76" y="62" width="6" height="7" rx="2" fill="#CBD5E1"/>
    <rect x="68" y="71" width="6" height="7" rx="2" fill="#CBD5E1"/>
    <rect x="76" y="71" width="6" height="7" rx="2" fill="#CBD5E1"/>
    <rect x="68" y="80" width="6" height="7" rx="2" fill="#CBD5E1"/>
    <rect x="76" y="80" width="6" height="7" rx="2" fill="#CBD5E1"/>

    <!-- Quadriceps / Thighs (HIGHLIGHTED BLUE) -->
    <path d="M54 114 C52 135, 54 165, 68 175 C70 155, 68 125, 54 114 Z" fill="url(#activeMuscle)" />
    <path d="M96 114 C98 135, 96 165, 82 175 C80 155, 82 125, 96 114 Z" fill="url(#activeMuscle)" />

    <!-- Adductors / Inner Thighs (HIGHLIGHTED BLUE) -->
    <path d="M68 118 L73 118 L73 162 L66 162 Z" fill="url(#activeMuscle)" />
    <path d="M82 118 L77 118 L77 162 L84 162 Z" fill="url(#activeMuscle)" />

    <!-- Knees (Neutral silver) -->
    <ellipse cx="66" cy="184" rx="5" ry="5" fill="#E5E7EB" />
    <ellipse cx="84" cy="184" rx="5" ry="5" fill="#E5E7EB" />

    <!-- Calves / Shin Front (HIGHLIGHTED BLUE) -->
    <path d="M60 192 C58 206, 62 230, 66 242 C70 230, 70 206, 68 192 Z" fill="url(#activeMuscle)" />
    <path d="M90 192 C92 206, 88 230, 84 242 C80 230, 80 206, 82 192 Z" fill="url(#activeMuscle)" />

    <!-- Feet -->
    <ellipse cx="66" cy="250" rx="5" ry="4" fill="#CBD5E1" />
    <ellipse cx="84" cy="250" rx="5" ry="4" fill="#CBD5E1" />
  </g>

  <!-- ==================== BACK VIEW (RIGHT) ==================== -->
  <g transform="translate(160, 10)">
    <!-- Head outline -->
    <ellipse cx="75" cy="24" rx="11" ry="14" fill="#D1D5DB" />
    <!-- Neck & Traps -->
    <rect x="71" y="36" width="8" height="10" fill="#E5E7EB" />

    <!-- Rear Shoulders (HIGHLIGHTED BLUE) -->
    <ellipse cx="46" cy="50" rx="9" ry="12" fill="url(#activeMuscle)" transform="rotate(15 46 50)"/>
    <ellipse cx="104" cy="50" rx="9" ry="12" fill="url(#activeMuscle)" transform="rotate(-15 104 50)"/>

    <!-- Upper Back / Rhomboids & Lats (Neutral silver) -->
    <path d="M56 46 L94 46 L86 85 L64 85 Z" fill="#E5E7EB" />
    <line x1="75" y1="46" x2="75" y2="105" stroke="#CBD5E1" stroke-width="2"/>

    <!-- Arms back -->
    <ellipse cx="38" cy="74" rx="6" ry="12" fill="#E5E7EB" />
    <ellipse cx="112" cy="74" rx="6" ry="12" fill="#E5E7EB" />
    <ellipse cx="30" cy="100" rx="5" ry="14" fill="#D1D5DB" />
    <ellipse cx="120" cy="100" rx="5" ry="14" fill="#D1D5DB" />
    <ellipse cx="25" cy="120" rx="4" ry="6" fill="#D1D5DB" />
    <ellipse cx="125" cy="120" rx="4" ry="6" fill="#D1D5DB" />

    <!-- Glutes (HIGHLIGHTED BLUE) -->
    <ellipse cx="64" cy="116" rx="12" ry="13" fill="url(#activeMuscle)" />
    <ellipse cx="86" cy="116" rx="12" ry="13" fill="url(#activeMuscle)" />

    <!-- Hamstrings (Neutral silver) -->
    <path d="M54 132 C54 148, 56 166, 68 174 C72 166, 72 148, 68 132 Z" fill="#E5E7EB" />
    <path d="M96 132 C96 148, 94 166, 82 174 C78 166, 78 148, 82 132 Z" fill="#E5E7EB" />

    <!-- Knees Back -->
    <ellipse cx="66" cy="184" rx="4" ry="4" fill="#CBD5E1" />
    <ellipse cx="84" cy="184" rx="4" ry="4" fill="#CBD5E1" />

    <!-- Calves / Gastrocnemius Back (HIGHLIGHTED BLUE) -->
    <ellipse cx="64" cy="208" rx="7" ry="16" fill="url(#activeMuscle)" />
    <ellipse cx="86" cy="208" rx="7" ry="16" fill="url(#activeMuscle)" />

    <!-- Achilles & Feet -->
    <line x1="64" y1="225" x2="64" y2="246" stroke="#CBD5E1" stroke-width="4" stroke-linecap="round"/>
    <line x1="86" y1="225" x2="86" y2="246" stroke="#CBD5E1" stroke-width="4" stroke-linecap="round"/>
    <ellipse cx="64" cy="250" rx="4" ry="3" fill="#D1D5DB" />
    <ellipse cx="86" cy="250" rx="4" ry="3" fill="#D1D5DB" />
  </g>
</svg>
''';

  // -------------------------------------------------------------
  // HELPER WIDGETS TO RENDER SVGS CLEANLY
  // -------------------------------------------------------------

  static Widget getSvg(String svgRaw, {double? width, double? height, BoxFit fit = BoxFit.contain}) {
    return SvgPicture.string(
      svgRaw,
      width: width,
      height: height,
      fit: fit,
    );
  }
}

# Roller Riot — Comprehensive Enhancement Plan

## Vision
Transform Roller Riot from a basic prototype into an exceptional, feature-rich roller derby game with polished visuals, deep gameplay, and professional presentation.

## Current State Assessment

### What Works
- Core 5v5 roller derby mechanics (push, evade, pass, zone-hold)
- Sim/AI/View architecture with 61 passing tests
- CC0 rigged character model with animations
- Basic arena, HUD, minimap, effects, audio
- Web deployment and automated testing

### What's Broken or Missing
1. **Visual Quality**: Camera too high/far, drab gray arena, minimal HUD, black shapes blocking view
2. **Menu System**: No splash screen, no main menu, no settings UI
3. **Game Feel**: No juice (screen shake, particles, sound feedback), no progression
4. **Features**: No power-ups, no special abilities, no customization, no replay system
5. **Polish**: No tutorial integration, no achievements, no stats tracking

## Enhancement Plan

### Phase 1: Visual Foundation (Priority: Critical) ✅ IN PROGRESS
**Goal**: Make the game look professional and match the reference art style.

1. **Camera System Overhaul** ✅ DONE
   - Lower, closer chase camera (y=4.5, z-offset=-7)
   - Smooth interpolation with velocity-based lookahead
   - Camera shake on impacts and goals
   - Dynamic FOV changes during boost

2. **Arena Redesign** ✅ IN PROGRESS
   - Vibrant neon track with team-colored zones ✅ (neon lane markings added)
   - Glowing lane markings and boundary lines ✅ (neon stripes on walls)
   - Animated crowd with team colors (partial - darker crowd added)
   - Dynamic lighting (spotlights, neon signs) (partial - corner posts with neon rings)
   - Remove black shapes blocking view ✅ (corner cylinders replaced with posts)

3. **Character Visuals** (TODO)
   - Team-colored uniforms with role-specific accessories
   - Trail effects during boost
   - Impact particles on collisions
   - Celebration animations on goals

4. **HUD Redesign** ✅ DONE
   - Top-center: Score plate with team colors, clock, "FIRST TO 5" banner ✅
   - Bottom-center: Boost meter with glow effect ✅
   - Bottom-right: Minimap with team-colored dots ✅
   - Bottom-left: Role indicator with icon ✅
   - Right-side: Hold progress bar with team color ✅

### Phase 2: Menu & Presentation (Priority: High) ✅ IN PROGRESS
**Goal**: Professional menu system with splash screen and settings.

1. **Splash Screen** ✅ DONE
   - Animated "ROLLER RIOT" logo with neon glow ✅
   - Fade-in/fade-out transitions (TODO)
   - Background music preview (TODO)

2. **Main Menu** ✅ DONE
   - Start Match, Settings, Quit buttons ✅
   - Animated background (arena preview or gameplay loop) (TODO)
   - Keyboard/gamepad navigation (TODO)

3. **Settings Menu** (TODO)
   - Audio sliders (master, music, effects)
   - Video settings (resolution, fullscreen, VSync)
   - Control remapping UI
   - Accessibility options (colorblind modes, screen shake toggle)

4. **Pause Menu** (TODO)
   - Resume, Settings, Restart Match, Quit to Menu
   - Match stats display

### Phase 3: Gameplay Depth (Priority: High) (TODO)
**Goal**: Add features that make the game more engaging and replayable.

1. **Power-Ups**
   - Speed boost (temporary speed increase)
   - Shield (temporary invincibility)
   - Magnet (attracts ball)
   - Spawn at random locations, collected by skating over them

2. **Special Abilities**
   - Each role gets a unique ability:
     - Jammer: "Blitz" (dash forward)
     - Enforcer: "Intimidate" (slow nearby enemies)
     - Playmaker: "Precision Pass" (accurate long-range pass)
     - Blocker: "Wall" (temporary damage reduction)
     - Flex: "Adapt" (copy nearest teammate's ability)
   - Cooldown-based, activated with special key

3. **Match Modes**
   - Standard (first to 5 goals)
   - Time Attack (most goals in 3 minutes)
   - King of the Hill (hold zone for longest time)
   - Custom (configurable rules)

4. **Progression System**
   - Earn points for goals, assists, blocks, evades
   - Unlock cosmetic items (team colors, trails, celebrations)
   - Stats tracking (matches played, win rate, favorite role)

### Phase 4: Polish & Juice (Priority: Medium) (TODO)
**Goal**: Make the game feel satisfying to play.

1. **Screen Effects**
   - Screen shake on impacts, goals, power-ups
   - Slow-motion on goals
   - Vignette during boost
   - Chromatic aberration on damage

2. **Particle Effects**
   - Dust trails when skating
   - Sparks on collisions
   - Confetti on goals
   - Neon trails during boost

3. **Audio Enhancements**
   - Dynamic music (intensity increases during close matches)
   - Spatial audio (crowd noise, skater sounds)
   - Voice lines ("GOAL!", "NICE PASS!", "BLOCKED!")
   - More sound effects (power-up pickup, ability activation)

4. **Feedback Systems**
   - Hit markers on successful pushes
   - Damage numbers
   - Kill feed (who blocked whom)
   - Match highlights replay

### Phase 5: Meta Features (Priority: Low) (TODO)
**Goal**: Add features that increase replayability and engagement.

1. **Tutorial System**
   - Interactive tutorial for each mechanic
   - Practice mode with unlimited boost
   - AI difficulty settings

2. **Achievements**
   - "First Goal", "Hat Trick", "Perfect Pass", "Untouchable"
   - Unlock cosmetics and titles

3. **Leaderboards**
   - Local high scores
   - Online leaderboards (if web export supports it)

4. **Replay System**
   - Record matches
   - Replay with different camera angles
   - Share replays (if web export supports it)

## Implementation Strategy

### Approach
1. **Work in small, testable increments** — each feature must pass tests before moving on
2. **Iterate visually** — screenshot after each visual change, compare to reference
3. **Maintain test coverage** — add tests for new features
4. **Performance-first** — profile before adding expensive effects
5. **No human feedback** — make all decisions based on best practices and reference art

### Order of Attack
1. ✅ Fix camera and arena visuals (Phase 1.1, 1.2)
2. ✅ Redesign HUD (Phase 1.5)
3. ✅ Add menu system (Phase 2)
4. Add power-ups and abilities (Phase 3.1, 3.2)
5. Add polish and juice (Phase 4)
6. Add meta features (Phase 5)

### Success Criteria
- Game looks professional and matches reference art style
- All 61 existing tests still pass
- New features have tests
- Web export works without console errors
- Game is fun and engaging to play

## Risk Mitigation
- **Performance**: Profile before adding effects, use object pooling, limit particle counts
- **Scope creep**: Stick to the plan, defer nice-to-haves
- **Test breakage**: Run tests after each change, fix immediately
- **Visual quality**: Screenshot and compare to reference after each visual change

## Timeline
- Phase 1: Visual Foundation — 3-4 sessions ✅ IN PROGRESS
- Phase 2: Menu & Presentation — 2-3 sessions ✅ IN PROGRESS
- Phase 3: Gameplay Depth — 4-5 sessions (TODO)
- Phase 4: Polish & Juice — 3-4 sessions (TODO)
- Phase 5: Meta Features — 2-3 sessions (TODO)

Total: 14-19 sessions to complete all phases.

## Recent Progress

### Session 1 (Current)
- ✅ Fixed camera: lower (y=4.5), closer (z-offset=-7), better lookahead
- ✅ Fixed arena: replaced black corner cylinders with posts + neon rings
- ✅ Added neon lane markings to floor
- ✅ Improved HUD: better positioning, colors, outlines
- ✅ Added menu system: splash screen + main menu
- ✅ Added debug overlay: FPS counter + debug info (toggle with F3)
- ✅ Darkened arena: darker walls, stands, crowd for better contrast
- ✅ All 61 tests still pass

### Next Session
- Add character trail effects during boost
- Add impact particles on collisions
- Add screen shake on goals
- Implement settings menu
- Add power-ups
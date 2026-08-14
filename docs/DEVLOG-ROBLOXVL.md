# Roblox Dev Log

## 2026-08-10 — Chairlift upper turnaround

- **Change:** Reparented the upper conveyors into the lift model, reversed the extended return rail, set the connector rails to `0.66` stud, rebuilt both slope-to-flat transitions with 10 Bezier chord segments each, rebuilt the bullwheel U-turn with 24 elliptical segments, and normalized the left transition thickness to `0.66` stud to remove its entry lip.
- **Reasoning:** The old conveyors had overlapping pitch transitions, coarse turn angles, an unresolved `BlueChair` lookup, and a return rail pushing toward the station. The denser continuous geometry lets the existing conveyor physics turn the chair without a scripted controller.
- **Verification:** A temporary physical chair traversed the full U-turn in multiplayer: entry at x≈`-488`, far arc at z≈`-589`, exit at x≈`-512` after 15 seconds, with connector height stable at y≈`168.2–168.4`. A 30-second retest moved all 12 production chairs with zero stalls; all 83 visible portal roller parts are non-collidable.
- **Tech debt:** None currently known for the upper turnaround; re-test if chair geometry, conveyor speed, or rail width changes.

## 2026-08-10 — Rig hello wave

- **Change:** Added `ServerScriptService.RigHelloWave` for the selected `Workspace.Rig`; it procedurally waves the right arm through the rig's existing `RightShoulder` and `RightElbow` `AnimationConstraint`s.
- **Reasoning:** The selected R15 rig uses `AnimationConstraint` instead of `Motor6D`, so the default R15 wave asset produced no joint weight. One server script directly drives the compatible native joints.
- **Verification:** Normal Play server reported `HelloWaveActive=true`; both shoulder and elbow transforms changed from identity with no runtime error.
- **Tech debt:** The wave is intentionally continuous; add an interaction trigger only if the NPC should wave on demand.

## 2026-08-10 — Snow bloom reduction

- **Change:** Reduced `Lighting.Bloom` from intensity `1.8` to `0.35`, raised its threshold from `1` to `1.4`, reduced its size from `24` to `18`, and changed `ExposureCompensation` from `0.15` to `-0.1`.
- **Reasoning:** The previous bloom affected ordinary white snow and clipped bright surfaces during Play.
- **Verification:** Play capture retains visible snow detail and scene contrast without the broad white glow.
- **Tech debt:** None; keep `Brightness=2.2` unless a separate night-lighting pass needs adjustment.

## 2026-08-10 — README documentation

- **Change:** Rewrote `README.md` from a bare title line into full project documentation: badge row (Luau, Roblox, Rojo v7.7, Aftman, GitHub), feature table (Wardrobe, Emote Wheel, Pose Toggle, Day/Night), control table, per-system flow diagrams (config → client → RemoteEvent → server), folder structure, dev setup (`aftman install` / `rojo serve` / syncback), a "add a new emote" guide, and tech stack.
- **Reasoning:** The README was a single title while the codebase already ships 4 gameplay systems across 3 merged feature branches; a new developer or AI session had no entry point into the architecture. The doc describes systems as read from `places/voice_128447933448074/explorer/`.
- **Tech debt:** None — documentation only. Refresh the README if any system (wardrobe, emote, pose, day/night) changes materially.

## 2026-08-10 — README humanize pass

- **Change:** Reworked the README prose against the humanizer + stop-slop checklists. Removed all em dashes (replaced with commas, periods, or colons), dropped decorative heading emojis, trimmed redundant boldface, and reverted heading casing to sentence case, e.g. "Development setup", "Struktur project", "Tech stack". Wording tightened to state facts directly.
- **Reasoning:** The first pass leaned on AI-typical markers (em dashes, emoji per heading, bold overload) that made it read mechanically.
- **Tech debt:** None. Structure, facts, and all commands are unchanged; only prose was rewritten.

## 2026-08-10 — Chairlift transition and cabin repair

- **Change:** Replaced 12 disconnected upper cabins with intact left/right clones from the working lower pair, kept cabins non-colliding with each other through `ChairliftCabin`, moved the pair that spawned inside the bend onto the straight rail at `Z=-430`, rebuilt each slope transition as the same two-piece layout used below, and increased the upper U-turn to 72 overlapping segments.
- **Reasoning:** The previous upper cabins had empty or separated connectors, while the generated transition segments were accidentally left without a Workspace parent. A small number of complete assemblies and two clean conveyor pieces per side remove both failure modes.
- **Verification:** Normal Play tracked 10 upper cabins for 14 seconds: zero cabins fell, the target completed the upper turn (`rounded=true`), and the largest hinge attachment gap stayed at `0.00074` stud. All four transition conveyors retain their `Spin` scripts.
- **Tech debt:** Re-test if conveyor speed, cabin clamp dimensions, or upper rail endpoints change.

## 2026-08-10 — Upper portal roller bank

- **Change:** Cloned the complete working roller bank from the lower portal onto the previously empty upper portal: 25 parts total, including 19 visible rollers, translated by the exact support offset `(0.5359, 8.9282, -64)`.
- **Reasoning:** Reusing the proven lower assembly keeps the upper tower visually and spatially identical without rebuilding or estimating each roller position.
- **Verification:** Source and clone have identical `24.9774 x 3.6799 x 11.5519` bounds with zero size error. Every cloned part is anchored and has collision, touch, and query disabled so the decorative bank cannot snag cabins.
- **Tech debt:** None; move the whole `UpperPortalRollers_453` model if the upper support location changes.

## 2026-08-10 — Restore upper rail gap

- **Change:** Restored the missing upper slope-to-flat connection with four `Main Conveyor` parts: one continued slope and one short flat segment on each travel lane.
- **Reasoning:** The roller banks were present, but the production rails ended around `Z=-382` and resumed around `Z=-410`, leaving an approximately 22-stud physical gap. The replacement follows the same two-piece layout used by the lower supports and overlaps each endpoint by `0.15` stud.
- **Verification:** Studio visual inspection shows both rails continuous. All four replacement parts are anchored, collidable, and contain an active `Spin` script with access to their parent's `BlueChair` speed value.
- **Tech debt:** Runtime traversal still needs a Play test after user approval.

## 2026-08-11 — Lower bullwheel collision clearance

- **Change:** Disabled collision and touch on 12 decorative parts inside the lower bullwheel turn, including the axle, support, base, frame, and wheel union. The 72 moving `Main Conveyor` curve segments remain collidable.
- **Reasoning:** The curve geometry was already continuous with a maximum endpoint gap of `0.08` stud, but the collidable white bullwheel structure intersected the cabin clamp path and could stop or eject chairs.
- **Verification:** A temporary production-chair clone completed the full turn in Play: entered on the right lane, crossed to the left lane, and exited at `Z=-567.64` without stalling. Seat height remained between `Y=157.46` and `158.59`.
- **Tech debt:** Several production chairs still fall earlier on the route near the mid-line supports; this is separate from the now-passing lower bullwheel.

## 2026-08-11 — Chairlift upper transition stabilization

- **Change:** Rebuilt both upper tower transitions as two straight, continuous `Main Conveyor` rails with identical `1.004 x 0.660 x 30.579` dimensions. Replaced the former flat-then-steep four-part kink, retained the established lower and upper endpoints, repaired one separated chair assembly, and applied the `ChairliftChair` collision group plus massless bodies and upright stabilization to all 24 chairs.
- **Reasoning:** The old two-piece transition introduced two abrupt pitch changes and slightly different left/right lengths, while fully collidable chair bodies could lock together at the roller tower. One continuous equal-size rail per lane removes the snag point; only each chair's cable grips remain collidable.
- **Verification:** Both new transition rails have the same dimensions and overlap their neighboring rails by `0.10` stud per end. A 12-second Play traversal reported zero chairs stalled in the transition zone; all chair connector-to-seat distances remained within the normal assembly range.
- **Tech debt:** The chairlift still relies on Roblox conveyor physics. Re-test the full route after changing cable endpoints, conveyor speed, or chair grip geometry.

## 2026-08-11 — Chairlift rail width normalization

- **Change:** Normalized all 105 `Main Conveyor` parts under `Workspace.ChristlumIdrive` to an exact `1.000` stud width and `0.660` stud thickness while preserving every segment's length and CFrame.
- **Reasoning:** Ten segments still used mixed cross-sections such as `1.004428 x 0.659999`, which left small visual and physical mismatches at rail joints.
- **Verification:** A full DataModel scan reports 105 matching rails and zero width/thickness mismatches. Studio capture confirms the transition remains connected.
- **Tech debt:** None for rail cross-section consistency; perspective can still make a rail aligned toward the camera appear wider.

## 2026-08-11 — Chairlift rail roll alignment

- **Change:** Normalized the CFrame roll of all 105 `Main Conveyor` parts so their cross-sections share the same world-up orientation. Positions, lengths, and travel `LookVector`s were preserved exactly.
- **Reasoning:** The older slope rails were rolled approximately 90 degrees, making their `1.000 x 0.660` cross-section appear reversed beside newer upright rails even though their Size values matched.
- **Verification:** Maximum `LookVector` change is `0`; maximum remaining roll deviation is `0.028` degrees. A Front-view Studio capture shows equal rail profiles on both lanes.
- **Tech debt:** None.

## 2026-08-11 — Chairlift ground flattening

- **Change:** Flattened a scoped `72 x 72` stud Snow terrain area centered at approximately `(-496, -236)` beneath the visible chairlift section. Terrain above the target plane was cleared and the ground volume was refilled uniformly; chairlift objects were untouched.
- **Reasoning:** The local surface ranged from `Y=6` to `Y=36.5`, creating a pronounced hump beneath the route.
- **Verification:** The center and four interior corner samples now all report `Y=8.0156`, the same voxel-quantized Roblox terrain height, with Snow material.
- **Tech debt:** The flatten boundary is intentionally scoped; expand or feather the outer edge only if the surrounding hillside should also be reshaped.

## 2026-08-11 — Occupied chair weight support

- **Change:** Added `ServerScriptService.ChairliftRiderSupport`. It binds all chairlift Seats, gives occupied chairs an upward `VectorForce` equal to the seated character's non-massless body weight, and assigns both chair assemblies to server network ownership while occupied. The force resets to zero when the rider leaves.
- **Reasoning:** Empty chairs are almost fully massless and remain on the conveyor, but a seated character adds physical mass through the Seat and HingeConstraint. The three small cable-grip colliders could not support that added gravity and the occupied chair slipped off the rail.
- **Verification:** The 71-line Script exists in ServerScriptService and its written source was read back successfully. Runtime occupied-chair Play testing is pending user approval.
- **Tech debt:** If avatar packages produce unusual forces beyond body weight, add a small configurable support multiplier only after measuring a failing avatar.

## 2026-08-11 — Deterministic kinematic chairlift

- **Change:** Removed the failed `ChairliftRiderSupport` force workaround and added `ServerScriptService.ChairliftKinematic`. The new controller reconstructs one closed path from all 105 `Main Conveyor` parts, anchors only the BaseParts inside the 24 chair models, spaces the chairs evenly, and moves each complete model with `PivotTo` during `PreSimulation`. Native Seats and SeatWelds remain active for riders.
- **Reasoning:** Conveyor and hinge physics could carry empty chairs but became unstable when an avatar added mass, producing repeated pileups, detached assemblies, and falls. One authoritative kinematic writer makes rider weight and decorative collisions irrelevant while retaining the existing rail geometry and seat behavior.
- **Verification:** Startup reports a `1144.69`-stud closed loop, `47.70`-stud chair spacing, and all 105 rails plus 24 chairs initialized. A real occupied Play test passed one complete circuit: `168.0` seconds and `1147.78 / 1144.69` studs travelled, with the occupant retained and checks every `0.5` seconds confirming no stall, detach, fall, or position jump.
- **Tech debt:** The controller intentionally asserts exactly 105 rails and 24 chairs. Update those two constants if the lift topology or fleet size changes; `ChairliftSpeed` is the only runtime tuning value.

## 2026-08-11 — Animated inventory and ice skating

- **Change:** Added StarterGui.InventoryGui with an animated inventory panel, an equipable Ice Skate item, visible skate blades, and a B keyboard toggle. Refactored StarterPlayer.StarterPlayerScripts.SprintScript to remove debug logging and add ice-skating movement.
- **Reasoning:** UIScale and CanvasGroup provide the open/close animation without disturbing layout. Skate movement reuses the existing movement controller so normal walking, skating, and sprinting do not compete over Humanoid.WalkSpeed.
- **Verification:** Studio UI preview confirmed the inventory layout. Play Solo passed with the character detecting an Ice test surface and switching to skate speed 26 without runtime errors from the new scripts.
- **Tech debt:** Inventory ownership and equipped state are client-only and do not persist between sessions. Move them to an authoritative server inventory only when items become earnable or persistent.

## 2026-08-11 — Native winter gear hotbar and momentum

- **Change:** Removed the custom InventoryGui and its single-blade skate implementation. Added native StarterPack tools named Ice Skates and Skis, plus StarterPlayerScripts.WinterGearController. Ice Skates render paired boots and metal blades; Skis render paired boards, bindings, and raised tips. SprintScript now yields movement control while winter gear is gliding.
- **Reasoning:** Native Tool instances provide Roblox's built-in bottom hotbar without maintaining another inventory UI. Glide velocity is stored independently from Humanoid movement so releasing input preserves momentum instead of behaving like a WalkSpeed or sprint bonus. Ice Skates activate on Ice and Glacier; Skis activate on Snow and receive downhill acceleration from the surface normal.
- **Verification:** Play Solo passed both gear paths, including hotbar equip, six visual components per gear, surface gating, and physics momentum. Ice Skates retained 13.53 from 18.76 studs per second after 0.5 seconds without input; Skis retained 16.03 from 19.36. A Studio capture confirmed both tools appear in the native hotbar, and ski orientation was then normalized to the character heading so the boards remain parallel.
- **Tech debt:** The gear models use safe primitive parts and have no custom hotbar icons. Replace them with reviewed mesh assets only when an art direction and trusted asset IDs are available; tune acceleration, drag, and maximum speed after hands-on hill testing.

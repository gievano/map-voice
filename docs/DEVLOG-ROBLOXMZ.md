# Gameplay VFX Dev Log

## 2026-08-10 - Connected multi-line aurora

### The Change

- Added editable lower and upper world-space arc nodes alongside the existing main arc in `Workspace.AuroraRig`.
- Extended `AuroraController` to render three connected aurora lines using a faint continuous Beam core, a wider smoky Beam glow, and the existing particle curtains.
- Kept the aurora fixed in the map and preserved its existing night fade schedule.

### The Reasoning

- Particle emitters alone spawn randomly, which created separated glowing blobs instead of continuous northern-light bands.
- The subtle core guarantees visual continuity while the smoky glow and particles soften the ribbon edges and retain organic depth.
- Offset lower, main, and upper paths provide multiple distinct silhouettes without wrapping the effect around the entire map.

### The Tech Debt

- Fine-tune Beam widths, opacity, and color after broader art review across different graphics quality levels.
- Consider a custom feathered ribbon texture or mesh if the built-in smoke texture shows seams or appears too flat.
- Profile particle overdraw and Beam rendering on lower-end devices.

# UI Gameplay Dev Log

## 2026-08-11 - Default and Winter Starlight nameplates

### The Change

- Added `ReplicatedStorage.NameplateConfig` as the shared contract for the `Default` and `WinterStarlight` styles.
- Added `ServerScriptService.NameplateService` to initialize and validate the server-owned `NameplateStyle` attribute and suppress Roblox's default overhead name.
- Added `StarterPlayer.StarterPlayerScripts.NameplateClient` to render custom BillboardGui nameplates for every player, rebuild them after respawn, and animate the Winter Starlight shimmer.

### The Reasoning

- Server-owned style state provides a safe integration point for future purchases, achievements, or staff permissions.
- Client-side rendering keeps decorative UI responsive and avoids replicating animated UI instances through the server.
- A shared style catalog prevents the server and client from drifting on valid style identifiers.

### The Tech Debt

- Add a player-facing selector and server-side entitlement checks before styles are unlockable in the published experience.
- Review visibility through obstacles and tune maximum distance after multiplayer testing.
- Complete a visual art pass with multiple Studio clients because automated Studio captures do not include BillboardGui layers.

## 2026-08-11 - Compact name-bar refinement

### The Change

- Refined only `StarterPlayer.StarterPlayerScripts.NameplateClient`.
- Added a compact charcoal rounded bar behind the Default display name while keeping the username below it.
- Reworked Winter Starlight into the same compact silhouette with a small star, tinted fill, and animated gradient border.
- Removed the oversized card, circular badge, title row, and accent line from the overhead design.

### The Reasoning

- A compact profile-strip adaptation remains readable above characters without covering the map or competing with nearby players.
- Sharing one silhouette between both variants makes the premium treatment feel like an upgrade instead of a separate UI system.

### The Tech Debt

- Tune bar width and text truncation with unusually long display names.
- Validate visual density with several players standing close together.

## 2026-08-11 - Auto-sized icy name bars

### The Change

- Refined only `StarterPlayer.StarterPlayerScripts.NameplateClient`.
- Recolored both variants with pale icy backgrounds and dark navy text for the winter map.
- Changed each name bar to horizontal automatic sizing so its background follows the rendered display-name width plus fixed padding.
- Kept the Winter Starlight star inside its automatic layout and preserved the animated border shimmer.

### The Reasoning

- Automatic sizing avoids oversized empty bars on short names while still expanding cleanly for long display names.
- Light ice colors provide a winter identity without relying on heavy decorative artwork.

### The Tech Debt

- Confirm the maximum Roblox display-name length remains inside the BillboardGui canvas at all supported UI scales.
- Revisit username contrast if future map areas use similarly light backgrounds without snow.

## 2026-08-11 - Distance-responsive nameplate scale

### The Change

- Refined only `StarterPlayer.StarterPlayerScripts.NameplateClient`.
- Added one shared camera-distance update for all active nameplates.
- Wrapped each nameplate layout in a scaled content container so the bar, text, username, star, and border shrink together.
- Added smooth interpolation from full size nearby to a readable minimum scale at long distance.

### The Reasoning

- Pixel-sized BillboardGui content otherwise remains visually large as the player zooms away from a character.
- A single centralized render update avoids creating a separate frame connection for every player.
- A minimum scale preserves readability near the nameplate's maximum display distance.

### The Tech Debt

- Tune the reference distance, curve exponent, and minimum scale after multiplayer camera testing.
- Profile the shared distance loop if the experience later supports unusually high player counts.

## 2026-08-11 - Responsive nameplate head spacing

### The Change

- Refined only `StarterPlayer.StarterPlayerScripts.NameplateClient`.
- Replaced the fixed three-stud vertical placement with a smoothly interpolated camera-distance offset.
- Kept the plate close to the head when zoomed in and gradually increased its world offset as it scales down at distance.

### The Reasoning

- A fixed world-space offset creates an exaggerated screen-space gap at close camera distances.
- Coordinating vertical placement with distance scaling preserves a compact silhouette without causing distant plates to overlap character heads.

### The Tech Debt

- Re-tune the close and far offset limits if custom character packages have unusually tall head accessories.

## 2026-08-11 - Close-range nameplate clearance

### The Change

- Tuned the responsive placement constants in `StarterPlayer.StarterPlayerScripts.NameplateClient`.
- Increased close-range clearance from 0.95 to 1.2 studs and flattened the distance curve to preserve compact medium and far spacing.

### The Reasoning

- The previous close offset allowed the username to overlap common hood and hair accessories.
- A small increase provides normal visual separation without returning to the original floating-nameplate gap.

### The Tech Debt

- Consider accessory-bound-aware placement if the catalog later permits exceptionally tall hats.

## 2026-08-11 - Username-to-head clearance tune

### The Change

- Increased the close-range minimum nameplate offset in `StarterPlayer.StarterPlayerScripts.NameplateClient` from 1.2 to 1.5 studs.
- Flattened the offset curve so medium-distance spacing remains unchanged and far spacing stays compact.

### The Reasoning

- The username still touched the player's hood at close zoom and needed a clear visual gap above the accessory.

### The Tech Debt

- Replace constant close clearance with accessory-bound-aware placement if future cosmetics vary substantially in height.

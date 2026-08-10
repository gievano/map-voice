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

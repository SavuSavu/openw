# Open world production plan

## Current playable area

București Drive is an original stylized city prototype. It compresses the city into a 1.4 × 1.4 km fictional street grid. The Athenaeum, Palace of Parliament and Arcul de Triumf are procedural interpretations. The seven stops are game locations. They do not form a navigational map of Bucharest.

The base game runs offline in Godot 4.8. The optional native convoy layers Cheetah over a local single-player world. It uses direct UDP, sends positions and heading for players on foot or in vehicles, and has no dedicated server. Guest reports are trusted for display. Traffic, pedestrians, rewards and police are local. Never use these reports for a competitive economy.

## Next releases in order

1. **Validate the street loop.** Keep a fixed route through all three landmarks for regression tests. Measure a four-way split, thermal throttling on Safari and Android Chrome, crashes during saves, memory after driving the perimeter three times and a low-memory cold start. Ship a device tier only after 30 minutes at p95 below 33.3 ms on mobile or 16.7 ms on desktop.
2. **Replace the block plan with a sourced Bucharest layout.** Establish data rights, attribution and provenance first. Bake a road and pavement graph offline with intersections, one-way rules, tram lines, the Dâmbovița, river crossings and landmark footprints. Retain the grid generator as a deterministic test fixture. Verify route connectivity before adding art. Give each district a local palette, skyline and Romanian street signs.
3. **Deepen the game.** Replace straight traffic loops with lane-following drivers and pedestrian crossings. Add garage selection, vehicle damage, motorcycles, accessible shops, apartment interiors, character customization, public transit, witnesses, searching patrols, day/night and original story contracts with multiple endings. A job must work alone before being enabled in co-op.
4. **Shared co-op world.** Implement host-verified driving input, seats, shared job clocks, inventory transactions, collisions and traffic in Cheetah simulation. Persist stable entity IDs on the host. Test late join and host loss before migration. Keep the four-player design target provisional until split-party measurements pass. A browser multiplayer release needs a compatible Cheetah web binding. The pinned Godot add-on has no web GDExtension. Do not silently add an alternate networking service.
5. **Expand through Europe.** First build continuous outskirts and a route to Brașov, then select the next area after testing storage and streaming costs. Use separate country packs and high-detail landmark cells. Add native Android, iOS and macOS release pipelines on appropriate signing hardware after real-device checks.

## Rendering and storage policy

The player vehicle uses rounded mesh rings, glass, wheel rims, trim and a close paint shader. Traffic receives simpler shapes. Building faces use runtime-generated texture tiles. Sector batches share meshes and materials. The street shader combines broad patches, wheel tracks and fine aggregate. Economy mode lowers internal resolution, removes real-time shadows and reduces draw distance. Keep the HUD at native resolution.

| Detail | Acceptance check |
|---|---|
| Bevels and silhouette | Measure radii against a real sample before marking an asset final. Retain outline corners, bake secondary edges and drop invisible seams. |
| Material calibration | Photograph the real finish at neutral exposure and grazing light. Compare base color, roughness response and specular width separately for glass, enamel, rubber, asphalt and exposed metal. |
| Surface history | Place dirt near contact surfaces and wheel spray, wear where objects touch, and subtle imperfections according to manufacturing process. Fade fine detail before specular shimmer. |
| Variation | Seed facade layout by cell, vary shades and decals, and inspect a moving street-length capture for obvious repeats. |
| Perceptual cost | Prioritize driving cues, road markings, approaching traffic, brake lights, silhouettes and touch readability. Keep the same gameplay collision on all tiers. |

Estimate projected size in pixels as physical size × render height / (2 × distance × tan(vertical FOV / 2)). For unimportant features below one pixel prefer a filtered texture or remove the detail. Use hysteresis when changing levels. A proposed effect must have before/after captures, GPU timing and memory deltas for each supported tier. Keep improvements within the frame target and record any exception. Current values are authored approximations. No claim of measured surface accuracy or universal performance.

## Engineering references

[Godot](https://godotengine.org/download/) · [Cheetah for Godot](https://purrnet.dev/docs/cheetah/godot) · [Direct networking](https://purrnet.dev/docs/cheetah/multiplayer/where-a-match-is-played/your-own-network) · [Chunked worlds](https://purrnet.dev/docs/cheetah/world/endless-worlds)

# Tramobby

Open project.godot in Godot 4.7.2, press F5, choose a level, and click PLAY.
This is a separate, self-contained Godot project with five playable 3D levels.
All five are available from the title screen. The 3D preview changes when
you select a level. Level completion offers NEXT LEVEL, replay, or level select.

## Five levels

1. Sky Spiral: the original easy rainbow spiral.
2. Lava Loop: an undulating route with lava along the landing edges.
3. Cloud Drift: mint/turquoise pads with more moving trampoline landings.
4. Frost Orbit: an icy-coloured spiral running in the reverse direction.
5. Neon Summit: smaller landings, saws and bright colours under a night sky.

Each level has 30 trampoline landings and exactly ten checkpoint flags:
150 landings and 50 checkpoints across the game. Routes, hazard placement,
moving-pad patterns, colours and environments vary by level.

## Rules

The character starts on a NORMAL platform above a giant base trampoline.
Jump from the start platform onto the first trampoline. The route circles
upward around the base. Landing on flags saves checkpoints in order.

You have FIVE pixel hearts. A missed landing or obstacle hit costs one
heart and starts a physical fall to the giant trampoline. It catches you
and guides a bounce back to the last saved checkpoint (or the normal
start platform if no flag has been reached). Damage happens only once
per fall. The fifth fall still reaches the base, then shows game over.
TRY AGAIN resets the current level with five hearts.

Every level starts with five hearts and its own checkpoints. Completed
level badges are remembered during this app session, not saved to disk.
Opening level select starts a fresh attempt; pause/resume preserves it.

## Controls

WASD or arrows: move relative to the camera.
Space: jump from the normal platform; hold while landing for a stronger bounce.
Right mouse button + drag: look around. The camera otherwise gently turns
toward the next landing. R: retry (costs a heart). Escape: pause/resume.

## Edit in Godot

main.tscn is the entry scene. The original level remains scenes/course.tscn.
The other four are scenes/level_02.tscn through scenes/level_05.tscn.
Open any course scene to edit it in the 3D editor. Pads expose Pad Index,
Checkpoint, Bounce Power and Drift; hazards expose Spin and Wobble.
scripts/levels.gd contains level descriptions and route profiles.
scripts/home.gd builds the pixel title screen and five-card level selector.

The project uses downloaded 3D models and downloaded pixel UI art,
rescaled, recoloured, adapted and assembled into courses. Invisible
primitive shapes provide physics; visible geometry is from the downloaded
models. All art is packed locally with no network calls or addons.

## Desktop web export

Compatibility rendering and a single-threaded Web export preset are included.
Install export templates matching Godot 4.7.2, create build/web, and export
Web to build/web/index.html. All five levels are included by the preset.
Upload all exported files together. For itch.io, ZIP that exported folder
with index.html at its root. This source ZIP is for importing into Godot,
not for uploading directly as a browser build. Native Godot was tested;
a browser export has not been executed here.

## Downloaded assets and credits

- Kenney Platformer Kit 4.1 (CC0): animated avatar, decks, flags, arrows,
  stars, saws, spikes and pipes.
  https://kenney.nl/assets/platformer-kit
  https://opengameart.org/content/platformer-kit-0
  See assets/LICENSE-Kenney.txt.
- Trampoline by Grab3D (CC0): https://grab3d.com/models/city/trampoline/
  assets/models/trampoline.glb is the original downloaded model.
  assets/trampoline_open.tscn removes triangles above its existing rim
  to remove the safety net. Its downloaded mat, springs and legs remain;
  no replacement trampoline geometry was hand-modelled.
  See assets/LICENSE-trampoline.txt.
- The exact Sketchfab trampoline linked in the chat was inaccessible
  for downloading. This downloaded flat-mat alternative is used instead.
- Cloud model from Kenney's Starter Kit 3D Platformer (MIT), recoloured:
  https://github.com/KenneyNL/Starter-Kit-3D-Platformer
  See assets/LICENSE-cloud.txt.
- Seamless Lava by StarNinjas (CC0):
  https://opengameart.org/content/seamless-lava
  See assets/LICENSE-lava.txt.
- Pixel hearts: Kenney Pixel Platformer (CC0), extracted from the original
  18x18 tiles without repainting: https://kenney.nl/assets/pixel-platformer
- Pixel panels/buttons: Kenney Pixel UI Pack (CC0):
  https://kenney.nl/assets/pixel-ui-pack
- Monogram pixel font by datagoblin (CC0): https://datagoblin.itch.io/monogram
  See assets/ui/CREDITS.txt. UI icons use nearest-neighbour filtering.

## Validation

Automated physics playthroughs completed every course and all 50 checkpoints
with hearts remaining. Checks exercised level-card selection, Play, Next
Level, replay and return to the title screen. Separate physics checks
covered all four obstacle types, one-heart-per-fall damage, the normal
starting platform, physical falls to the mega trampoline, guided checkpoint
returns, five-fall game over, fresh restart, and a return to checkpoint nine
from the opposite side of the base. Screenshots were visually checked in
Godot 4.7.2 Compatibility rendering. Test/build scripts are in dev/.

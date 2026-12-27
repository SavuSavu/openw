# București Drive

[Play in the browser](https://savusavu.github.io/openw/play/) · [Game and downloads](https://savusavu.github.io/openw/) · [Production plan](PLAN.md)

An original open-world courier game built in Godot 4.8. Explore a fictional 1.4 km square of Bucharest, including interpretations of the Romanian Athenaeum, Arcul de Triumf and Palace of Parliament. The city, vehicle bodies, facades and road textures are generated locally.

![Red courier sedan in the city](site/drive.png)

Drive to the yellow ring and slow below 18 km/h to collect a parcel. Reach the destination before time runs out. Escape any patrol before you can deliver. Completed jobs, cash and paint persist on this device. Play in landscape on a phone.

| Input | Action |
|---|---|
| WASD or arrows | Drive, reverse or walk |
| Space | Brake or sprint |
| Left drag | Orbit camera |
| E | Exit when stopped, enter when near the car |
| R / M | Recover car / map |
| C | Respray for 100 lei |
| Q / V | Toggle graphics / audio |
| N | Native convoy menu only |

## Run and export

Open `game/project.godot` with [Godot 4.8 stable](https://godotengine.org/download/archive/4.8-stable/) and press F5. The base game has no downloaded assets or server dependency. From the repository root with Godot in PATH and matching export templates installed, run the following in a POSIX shell.

```sh
mkdir -p build/web build/windows build/linux
godot --headless --path game --import
godot --headless --path game --quit-after 30 -- --smoke
godot --path game --resolution 1280x720 --disable-vsync -- --benchmark
godot --headless --path game --export-release Web
godot --headless --path game --export-release Windows
godot --headless --path game --export-release Linux
```

The smoke test uses a separate save slot. Check for the PASS message. The benchmark reports a short warm sample of 90 frames in economy mode. It is not a GPU profiler. The Web export requires HTTP(S) and WebGL 2. Serve the whole export directory, including both JavaScript audio worklets. To check a deployed build, install Chrome and playwright-core, then use `GAME_URL=https://savusavu.github.io/openw/play/ node tests/web.cjs` after creating the build directory.

## Native LAN convoy

Run `python prepare_native.py godot` with Git and Python 3 installed. The optional build stages the game in `build/convoy` and downloads the pinned [PurrNet Cheetah add-on](https://github.com/PurrNet/Cheetah-Godot/tree/8994ad1fc7b04d5bd31e7e6879331229aaaa9dcc) and its compiler. Start this project with `godot --path build/convoy`. On one player press N and Host LAN. On another enter the host's LAN IP and port 7777, then Join. Close the menu to drive. Use the same build on both machines. For local testing, add `-- --host --probe` and `-- --join --probe` to two separate runs and check for the remote position message.

This is a trusted-player convoy experiment. Friends see one another drive or walk. Each player has local jobs, traffic and patrols. The host must remain connected. The standard web and desktop downloads are solo. There is no public matchmaking, relay requirement or common account service.

## Publishing

The GitHub Actions workflow verifies official Godot download hashes, tests the game, exports three targets and deploys a static site. Select GitHub Actions as the repository's Pages source. Build output and user saves stay out of version control.

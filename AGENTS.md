# Project workflow

- Run `env -u RIMWORLD_MOD_DIR ./scripts/build-quiet.sh` for the local Release build and all checks. It never deploys.
- Set `RIMWORLD_MOD_DIR` to the RimWorld 1.7 `Mods` directory to also deploy and create the ZIP. A running game stops the deployment.
- The command prints `ok`, or the failed step and the log path.
- `.steam-mods.json` repeats the mod version, the package versions and the image sizes for `modctl validate` in steam-mods. Update it when they change.
- The staged mod is `.builds/package/RimGPT`. The ZIP is `.builds/RimGPT.zip`.
- Keep `scripts/rimworld_deploy_guard.py` as rendered from the steam-mods template. `scripts/workflow.py` owns the package and installation rules.
- The workflow never stops or starts RimWorld.
- Direct `dotnet build` compiles only. Use the quiet workflow for packaging and installation.
- Read `scripts/README.md` for the required published baseline and its provenance.
- Preserve `1.6/`, `Older/`, `Defs/`, `Textures/` and `Libraries/`. Put current builds and resource changes under `1.7/`.
- The tracked 1.6 DLL differs from the published Workshop baseline. Never package the tracked DLL as the legacy payload.

- `Directory.Build.props` owns the mod version. Bump it for a port.
- Every normal build syncs `About/About.xml` and `About/Manifest.xml` from that version owner.
- Installation must preserve matching frozen payload files in place, including their inodes and modification times.
- If an existing installation has missing, changed or additional frozen payload files, fail before changing installed files.

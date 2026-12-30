# 3D models

Put Roblox model files (`.rbxm` or `.rbxmx`) in this folder.
Rojo copies every model file here into `ReplicatedStorage.Assets` in Studio.
The file name becomes the model name: `StoreProps.rbxm` -> `ReplicatedStorage.Assets.StoreProps`.
Rojo ignores this README.

## Steps for each Sketchfab (or other) model

1. On Sketchfab, download the **FBX** file (original format).
2. Unzip the downloaded file.
3. In Roblox Studio, use **File -> Import 3D** and pick the `.fbx` file, or drag the `.fbx` into the viewport.
   Studio uploads the meshes and textures to your Roblox account and puts the model in Workspace.
4. In the Explorer, right-click the imported model and click **Export Selection...**
   Save it into this folder as `assets/models/<Name>.rbxm`.
   If the save dialog offers "Roblox XML Model (*.rbxmx)", pick that format instead. It is easier to read.
5. Push the file to GitHub, or copy it into the local project folder that `rojo serve` uses.
   Rojo then syncs it to `ReplicatedStorage.Assets.<Name>` in Studio.
6. Tell Buffy the model name. Buffy then writes the Luau code that places the model in the map.

## Notes

- If Studio asks you to publish the place before the import: use **File -> Publish to Roblox** once.
  The place owner owns the uploaded meshes.
- Click **COPY CREDITS** on the Sketchfab download window and save the text in `CREDITS.md` at the repo root.
  Many free Sketchfab models need this credit.
- The model's own `PivotTo` and `ScaleTo` work well when Buffy places it from Luau.

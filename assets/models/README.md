# 3D models

Put Roblox model files (`.rbxm` or `.rbxmx`) in this folder.
Rojo copies every model file here into `ReplicatedStorage.Assets` in Studio.
The file name becomes the model name: `StoreProps.rbxm` -> `ReplicatedStorage.Assets.StoreProps`.
Rojo ignores this README.

## Steps for each Sketchfab (or other) model

1. On Sketchfab, download the **FBX** file (original format).
2. Unzip the downloaded file. If the zip has texture images (PNG or JPG files), keep them next to the `.fbx` file.
3. In Roblox Studio, use **File -> Import 3D** and pick the `.fbx` file, or drag the `.fbx` into the viewport.
   Studio uploads the meshes and textures to your Roblox account and puts the model in Workspace.
4. In the Explorer, right-click the imported model and click **Export Selection...**
   Save it as `<Name>.rbxm`. Use only letters and numbers in the name, for example `StoreProps.rbxm`.
   If the save dialog offers "Roblox XML Model (*.rbxmx)", pick that format instead. It is easier to read.
5. Put the file on GitHub:
   - On the GitHub website, open `assets/models`, click **Add file -> Upload files**, drop the file there, then click **Commit changes**.
   - Or copy the file into your local project folder and push it with git.
   Rojo then syncs it to `ReplicatedStorage.Assets.<Name>` in Studio.
6. Tell Buffy the model name. Buffy then writes the Luau code that places the model in the map.

## Notes

- If Studio asks you to publish the place before the import: use **File -> Publish to Roblox** once.
  The place owner owns the uploaded meshes.
- If the imported model looks gray in Studio, the textures are missing. Tell Buffy.
- **Gray boxes in Play instead of the model:** Roblox loads the part, but not the mesh file. Meshes uploaded by Import 3D are private to the place where you imported them. Check the Output line from `Props`: it shows the first mesh id.
  1. Publish the place first: **File -> Publish to Roblox**. Give the experience a name, for example "The Last Shift".
  2. Press Play again. If the model still shows as gray boxes, import the FBX again in this same place: **File -> Import 3D**, pick the same FBX, and wait for the upload.
  3. Select the imported model in the Explorer, right-click it, click **Export Selection...**, and save it as `StoreProps.rbxm` again.
  4. Replace `assets/models/StoreProps.rbxm` in the repo with the new file. Keep the part names (`Cube.xxx`, `Cylinder.xxx`). The game code needs no change.
- Click **COPY CREDITS** on the Sketchfab download window and save the text in `CREDITS.md` at the repo root.
  Many free Sketchfab models need this credit.

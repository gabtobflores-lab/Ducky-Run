# How Doomsday was made

Everything here is our own: modelled, simulated and filmed by these scripts. Run them in an empty folder (Python with `bpy`, numpy, scipy, numba, Pillow, OpenCV and OpenEXR).

1. `plan.py`, `city.py`: the drowned avenue and the last tower, modelled and lit once in Blender (light of the fire, light of the sky, fires, depth, light in the air, the mirror in the water) into `full/`.
2. `sky.py`: the storm over the city, marched as a volume, lit from the horizon behind it.
3. `sim/fall.py`: the tower as 1,429 bays held together by joints that break; a stone takes out its foot, it topples like a felled tree and comes apart in the air. `pack.py` turns that into `fall.bin`.
4. `sim/dust.py`, `sim/shoot.py`: the dust of it as a fluid, then filmed as a lit cloud, 45 pictures. `dustatlas.py` puts them on `dust.webp`, with how each moves into the next.
5. `comp3.py`: the finished picture, as the live scene has to look. `atlas.py`: the sheets `city.webp`, `tint.webp`, `light.webp`.
6. `fill.py`: tells the shaders where everything lies. `still.js`: `still.webp`, for phones without WebGL (before and after, side by side).

Live, `SKYGL.doom()` draws the tower from its pieces (`life.glsl`), the light in the air with the tower's shadow in it (`pass.glsl`), then the street, storm, dust and water (`sky.glsl`). `overlay.js` holds the clock.

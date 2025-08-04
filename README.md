
# 🫧 Drunk Divers™ — A Subpar Technologies™ Simulation

**Built on Game Base 2D for Godot 4**

> *“They said science needs brave volunteers. We said: ‘How about desperate drunks?’”*

![main\_menu](menu.png)


Inspired by *Iron Lung*, flavored with budget cuts and poor decisions.

---

## 🧾 About

**Drunk Divers™** is a lo-fi psychological dive sim where **you pilot a crusty submersible** as an underqualified "volunteer" in a deep-sea expedition.

Hired by the ever-reputable **Subpar Technologies™**, you must:

* Monitor sonar to identify anomalies.
* Manually align your rust bucket to take scientific photos.
* Manage oxygen and your **increasingly impaired sanity**.
* Most importantly: **try not to die.**

> Built on a customized version of **Game Base 2D**, the project provides solid architectural scaffolding for 2D Godot 4+ games.

---

## 🎮 Install

📦 Requires **Godot 4.1 or above**
Fork this repo, open in Godot, and hit play.

Sprites include a **free homeless character** sprite from CraftPix:
[craftpix.net/freebies/free-homeless-character-sprite-sheets-pixel-art](https://craftpix.net/freebies/free-homeless-character-sprite-sheets-pixel-art/?srsltid=AfmBOorCXMf0XGnLUI4NQ4wWp6n8eQdRRQyaIqNM2FaFPEPDjxwnIv7b)

or go to releases, and download the APK
https://github.com/Aizhee/DrunkDivers/releases

---

## 🧠 Features

### ☠️ Core Gameplay

* First-person console interaction in a submersible
* Sanity and oxygen management under pressure
* Manual navigation via sonar and radar pings
* Photographing mysterious anomalies (for "science")
* Drunk driving simulation via control distortion
* Multiple endings depending on your discoveries (or lack of)

### 🛠️ Systems (Inherited & Modified from Game Base 2D)

* Audio manager with ambient looping and SFX triggers
* Seamless scene transitions with glitchy shaders
* Adjustable difficulty states ("Sober", "Tipsy", "Wasted", and "Blacked Out")

### 🖼️ UI

* CRT-styled in-game screen interface
* Flickering, chromatic aberration & distortion
* Oxygen + sanity meters integrated in cockpit
* Objective notification system
* Camera with image-generating visual feedback

### 🏃‍♂️ Movement & Controls

* Helm rotation, depth throttle, and forward/backward nav
* Speed affects oxygen consumption (yes, that's your fault)
* Progressive intoxication distorts responsiveness and camera motion

### 🎨 Shaders

* CRT screen flicker and scanline post-processing
* Glitch transitions and drunk camera wobble
* Light flicker, directional glow, 2D screen overlays

### 🎥 Cameras

* Main cockpit camera
* Radar (top-down) minimap
* Fixed screenshot cam used for anomaly capture

---

## 📁 Folder Breakdown

| Folder            | Description                                |
| ----------------- | ------------------------------------------ |
| `scenes/`         | Main levels, cockpit, terminals, UI        |
| `scripts/`        | Navigation, sanity, audio, camera handling |
| `assets/sprites/` | Includes diver sprite, UI overlays, SFX    |
| `audio/`          | Looped tracks + randomized calls           |
| `addons/`         | Optional Godot addons for extended logic   |

---

## 🎨 Credits

* **Base Architecture**: [Game Base 2D by GuilhermeGSousa](https://github.com/GuilhermeGSousa/game-base-2D)
* **Character Sprite**: [CraftPix Freebie](https://craftpix.net/freebies/free-homeless-character-sprite-sheets-pixel-art/?srsltid=AfmBOorCXMf0XGnLUI4NQ4wWp6n8eQdRRQyaIqNM2FaFPEPDjxwnIv7b)
* **Music & SFX**: Public domain sources + custom distortion effects

---

> *Warning: Subpar Technologies™ is not responsible for hallucinations, implosions, or unpaid overtime.*

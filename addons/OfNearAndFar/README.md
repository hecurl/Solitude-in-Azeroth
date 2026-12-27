# Of Near and Far

**[Download ZIP](../../downloads/OfNearAndFar.zip?raw=1)** · [All addons](../../README.md) · [Quick guide](#quick-guide) · [Full guide](README.txt)

Upgrading from ViewDistanceAutoAdjuster? Close WoW and remove the old ViewDistanceAutoAdjuster folder from Interface/AddOns before installing OfNearAndFar. To keep your settings, copy ViewDistanceAutoAdjuster.lua to OfNearAndFar.lua in each character’s WTF SavedVariables folder before your first login. Keep the original as a backup.

[On foot](#camera---on-foot) · [NPC conversations](#camera---npc-conversations) · [Riding](#camera---riding) · [Flight paths](#camera---flight-paths)

## Camera - On foot

Set your walking distance with the mouse wheel. The camera returns to it when you dismount.

![On foot in a forest clearing with a deer nearby](../../screenshots/OfNearAndFar/on-foot.webp)

<img src="../../screenshots/WhisperingAvatar/feature-divider.svg" width="100%" height="20" alt="">

## Camera - NPC conversations

The camera moves into first person when you open a supported NPC window. Close it to return to your previous view.

![First-person view of Chromie with the quest window open](../../screenshots/OfNearAndFar/conversation.webp)

<img src="../../screenshots/WhisperingAvatar/feature-divider.svg" width="100%" height="20" alt="">

## Camera - Riding

Mounting zooms out by 8 units by default.

![A wider view from the saddle along a stone road beside purple crystals](../../screenshots/OfNearAndFar/mounted.webp)

<img src="../../screenshots/WhisperingAvatar/feature-divider.svg" width="100%" height="20" alt="">

## Camera - Flight paths

Flight paths and vehicles use the same distance setting as riding.

![A hippogryph flying past a purple crystal toward the coast](../../screenshots/OfNearAndFar/flight.webp)

---

<a name="controls"></a>

## Quick guide

| Command | What it does |
| --- | --- |
| `/ofnearandfar` | Show the current settings. |
| `/ofnearandfar mount 8` | Add 8 units on the next mount. Choose 0–30. Zero disables extra riding zoom. |
| `/ofnearandfar off` | Stop automatic zoom and restore the saved view. |
| `/ofnearandfar on` | Resume automatic zoom. |

The addon uses camera slots **4 and 5**. Restoring a view can also restore its angle. Use one automatic camera addon at a time.

Set your normal view with the mouse wheel. Dismount to return to that view.

[Full guide](README.txt) · [Back to top](#of-near-and-far)

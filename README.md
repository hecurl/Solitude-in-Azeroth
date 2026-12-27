# Solitude in Azeroth

![A traveler looks across a stream toward glowing crystals and thinks, “I should look a little more closely ahead.”](screenshots/WhisperingAvatar/main-thought.webp)

I started wondering how much of Azeroth I was missing while I watched the little arrow on the map. I wanted to find my way by the bend in a river, get lost now and then, and remember the road home.

That’s why I made Solitude in Azeroth. The interface fades, the map leaves room for guesswork, and the character I travel with has thoughts of their own. Somewhere along the way, playing solo began to feel like having company.

[Join me on YouTube for a quiet walk through Azeroth - Through the eyes of avatars](https://www.youtube.com/@hecurlgaming/streams)

## Addons for WoW 3.3.5a

| Addon guide | What it does |
| --- | --- |
| [Whispering Avatar](addons/WhisperingAvatar/README.md) | Hear your character’s thoughts and keep a weekly diary. |
| [The Sound of Thousands](addons/TheSoundOfThousands/README.md) | Hear a city murmur, an owl calling at dusk or water dripping deep in a cave. |
| [Dumb Map](addons/DumbMap/README.md) | Read the map without pins or a player arrow. |
| [HUD Nullifier](addons/HUDNullifier/README.md) | Fade the interface while exploring. |
| [Uncounted](addons/Uncounted/README.md) | Hide floating XP numbers. |
| [Of Near and Far](addons/OfNearAndFar/README.md) | Zoom in for conversations and out for riding. |
| [Seeling Night](addons/SeelingNight/README.md) | Watch dusk turn into a deeper night. |
| [Bleeding Wounds](addons/BleedingWounds/README.md) | See bloodstains as your health drops. |

## Installation

Close WoW and extract the [full collection](downloads/Solitude-in-Azeroth.zip?raw=1) into `Interface/AddOns`. Each addon gets its own folder.

### Upgrading from older folders

Remove only the old folders listed below from `Interface/AddOns` before extracting the ZIP. Keeping both versions can load the same addon twice.

| Old folder | New folder |
| --- | --- |
| `BloodyScreen` | `BleedingWounds` |
| `ViewDistanceAutoAdjuster` | `OfNearAndFar` |
| `XPGainPopGone` | `Uncounted` |

To keep your color and camera settings, open `WTF/Account/<account>/<realm>/<character>/SavedVariables` while WoW is closed. Before your first login, copy `BloodyScreen.lua` to `BleedingWounds.lua` and `ViewDistanceAutoAdjuster.lua` to `OfNearAndFar.lua` if present. Keep the originals as backups and leave existing destination files alone. Repeat for each character. Uncounted has no settings to copy.

## License

**© 2026 hecurl. All Rights Reserved.** You can play for free and customize the addons privately. Please share the official download link. Redistribution and publication of modified versions require prior written permission. Third-party licenses still apply. [Read the full terms](LICENSE).

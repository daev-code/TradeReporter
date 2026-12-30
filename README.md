# TradeReporter for WoW Forever

Says in chat what you gave and received in a trade. For the WoW Forever client (Interface 16001). Not tested on Blizzard's servers.

## Where it comes from

| | |
|---|---|
| Fork of | https://github.com/madamsmall/TradeReporter |
| Started from | commit [`8d5d98cb91`](https://github.com/madamsmall/TradeReporter/commit/8d5d98cb9150f0b49734ef0fa77d223c95a7ffcb), version 1.0.0 |
| Authors | Madamsmall |
| Licence | none stated |

This isn't the authors' version but, at least for now, a quick fix of it. If you want to contribute, please consider
the original first: see [CONTRIBUTING.md](CONTRIBUTING.md). Problems with our changes belong here, not with the authors.

## What we changed

- Adapted to the Forever client.
- An offer that changed between two accepts is no longer reported with its old items.
- Items without a link, enchants in the last slot and full bags are handled.
- Text the game hides is left alone.

More in [CHANGELOG.md](CHANGELOG.md). [Every changed line](https://github.com/daev-code/TradeReporter/compare/8d5d98cb91...master).

## Install

`git clone https://github.com/daev-code/TradeReporter.git` in `Interface\AddOns`, or give that link to a tool that installs addons
from git. If you download the zip instead, rename the folder in it to `TradeReporter`: the game needs that exact name.

It replaces the original version: both use the same folder and settings.

## Tests

Offline, against a simulated game. They need Python with `lupa` and nothing else.

    python -I tests/all.py

`tests/client_names.txt` lists the client's functions and events. Add a name there if a test says it's unknown but the
client has it.

---

The original readme:

This addon exists to give the player a visual record of items and money traded to them. Currently in Wow Forever, items and money given or received in trade are not recorded or reported after the trade button is pressed, and there is no way to verify or return to that information after.

<p align="center">
  <img src="assets/cover.png" alt="Kami Storage" width="720">
</p>

# Kami Storage: Grounded 2

Bigger stacks, bigger chests and pallets, and logs, stems and grass planks that go in the backpack instead of
on your shoulders.

> 🇧🇷 [Leia em português](#português)

## Options

| Option | Values |
|---|---|
| Bigger stacks | 50 · 100 · 250 · 500 · 999 · 2500 · 9999 items per stack (tools and weapons stay at 1) |
| Bigger chests | **Huge** or x2 · x3 · x4 · x5 · x10 |
| Logs and planks in the backpack | on / off |
| Bigger pallets | x2 · x3 · x4 · x5 · x10 |

**Huge** chests: chest 50, side table 50, big chest 60, trash can 60, dressers 70, tier 3 chest 70, cask 70,
fridge 70. These are the sizes of the Better Storages (Huge) mod, so chests filled with it keep everything.

- Chests and pallets get their size the moment the game creates them, before your save fills them, so
  nothing above the game's own size is dropped while a world loads.
- Stacks are changed while you are still in the main menu, before a save is loaded.
- Above the game's own size a pallet works, but its pile stops growing on screen.

## Requirements

- Grounded 2 (Steam)
- [UE4SS for Grounded 2](https://www.nexusmods.com/grounded2/mods/259)
- Optional: [KamiHub](https://github.com/kamibiel/kami-hub) for the in-game menu (F6)

## Installation

Copy the `KamiStorage` folder into `...\Grounded2\Augusta\Binaries\Win64\ue4ss\Mods\`
(it already contains `enabled.txt`). The options start **off**: turn them on in the KamiHub menu or in
`KamiStorage\config.ini`.

**Coming from Better Storages / Bigger Stacks / Bigger Pallets?** Turn on Bigger stacks (999), Bigger chests
(Huge) and Bigger pallets (x10) in `config.ini` first, then remove the .pak files, then load your save.

## Good to know

- ⚠️ Items above the game's limits can be lost if you **save with the mod (or an option) off**. Back up your
  save before removing the mod.
- Pure UE4SS Lua mod: no game files are replaced.
- Multiplayer: install it on the host (and ideally on every player).
- Log: `...\Win64\ue4ss\UE4SS.log`, lines starting with `[KamiStorage]`.

## Credits

Replaces the author's use of [Better Storages / Bigger Pallets](https://www.nexusmods.com/grounded2/mods/25),
[Bigger Stacks All 999](https://www.nexusmods.com/grounded2/mods/8) and NoHaulPlus. Independent code; no files
from them are included.

## License

[MIT](LICENSE). Not affiliated with Obsidian Entertainment, Xbox Game Studios or Microsoft.

---

## Português

Pilhas maiores (até 9999), baús **Enormes** ou x2 a x10, paletes x2 a x10, e troncos, talos e tábuas de grama
na mochila em vez de nos ombros. Tudo começa desligado: ligue pelo menu do KamiHub (**F6**) ou pelo
`config.ini`. ⚠️ Faça backup do save antes de remover o mod: itens acima do limite do jogo podem sumir se
salvar com ele desligado. Instalação: copie a pasta `KamiStorage` para `...\Win64\ue4ss\Mods\`.

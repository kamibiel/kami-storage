-- KamiStorage: menu shown by KamiHub. Also the list of options and their defaults for the mod itself.
local function x(n) return { v = "" .. n, en = "x" .. n, pt = "x" .. n } end
return {
    title = { en = "Storage", pt = "Armazenamento" },
    description = { en = "Stack sizes, chests, pallets and backpack.", pt = "Pilhas, baús, paletes e mochila." },
    order = 20,
    config = "config.ini",
    items = {
        { key = "Enabled", type = "toggle", default = true,
          label = { en = "Mod enabled", pt = "Mod ligado" },
          note = { en = "Careful: items above the game's limits can be lost when you save with it off.",
                   pt = "Cuidado: itens acima do limite do jogo podem sumir se salvar com ele desligado." } },

        { type = "header", label = { en = "Stacks", pt = "Pilhas" } },
        { key = "StacksOn", type = "toggle", default = false,
          label = { en = "Bigger stacks", pt = "Pilhas maiores" } },
        { key = "StackSize", type = "choice", default = "999", needs = { StacksOn = true },
          label = { en = "Items per stack", pt = "Itens por pilha" },
          note = { en = "Every item that stacks. Tools and weapons stay at 1.", pt = "Todo item que empilha. Ferramentas e armas continuam 1." },
          options = {
              { v = "50", en = "50", pt = "50" }, { v = "100", en = "100", pt = "100" },
              { v = "250", en = "250", pt = "250" }, { v = "500", en = "500", pt = "500" },
              { v = "999", en = "999", pt = "999" }, { v = "2500", en = "2500", pt = "2500" },
              { v = "9999", en = "9999", pt = "9999" },
          } },

        { type = "header", label = { en = "Chests", pt = "Baús" } },
        { key = "ChestsOn", type = "toggle", default = false,
          label = { en = "Bigger chests", pt = "Baús maiores" },
          note = { en = "Chests, fridges, dressers, casks and side tables.", pt = "Baús, geladeiras, cômodas, barris e mesinhas." } },
        { key = "ChestSize", type = "choice", default = "huge", needs = { ChestsOn = true },
          label = { en = "Chest slots", pt = "Espaços dos baús" },
          note = { en = "Huge: chest 50, big chest 60, dressers and tier 3 70, fridge 70. xN: N times the game's size.",
                   pt = "Enorme: baú 50, baú grande 60, cômodas e nível 3 70, geladeira 70. xN: N vezes o tamanho do jogo." },
          options = { { v = "huge", en = "Huge", pt = "Enorme" }, x(2), x(3), x(4), x(5), x(10) } },

        { type = "header", label = { en = "Backpack", pt = "Mochila" } },
        { key = "NoHaulOn", type = "toggle", default = false,
          label = { en = "Logs and planks in the backpack", pt = "Troncos e tábuas na mochila" },
          note = { en = "Logs, stems and grass planks stack in the backpack instead of on your shoulders.",
                   pt = "Troncos, talos e tábuas de grama empilham na mochila em vez de ir nos ombros." } },

        { type = "header", label = { en = "Pallets", pt = "Paletes" } },
        { key = "PalletsOn", type = "toggle", default = false,
          label = { en = "Bigger pallets", pt = "Paletes maiores" },
          note = { en = "Log, plank, stem and other pallets.", pt = "Paletes de tronco, tábua, talo e outros." } },
        { key = "PalletSize", type = "choice", default = "10", needs = { PalletsOn = true },
          label = { en = "Pallet capacity", pt = "Capacidade dos paletes" },
          note = { en = "Above the game's size the pallet works, but its pile stops growing on screen.",
                   pt = "Acima do tamanho do jogo o palete funciona, mas a pilha para de crescer na tela." },
          options = { x(2), x(3), x(4), x(5), x(10) } },
    },
}

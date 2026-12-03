-- Catálogo público compartilhado pela interface e pela lógica do servidor.
local characters = {
	{ id = "common_1", name = "Comum 1", rarity = "Comum", weight = 300, incomePerSecond = 3 },
	{ id = "common_2", name = "Comum 2", rarity = "Comum", weight = 150, incomePerSecond = 5 },
	{ id = "common_3", name = "Comum 3", rarity = "Comum", weight = 100, incomePerSecond = 7 },
	{ id = "rare_1", name = "Raro 1", rarity = "Raro", weight = 90, incomePerSecond = 10 },
	{ id = "rare_2", name = "Raro 2", rarity = "Raro", weight = 75, incomePerSecond = 15 },
	{ id = "rare_3", name = "Raro 3", rarity = "Raro", weight = 60, incomePerSecond = 20 },
}

local totalWeight = 0
for _, character in ipairs(characters) do
	totalWeight += character.weight
end

local GameConfig = {
	Roll = {
		Cost = 75,
		TotalWeight = totalWeight,
		Characters = characters,
	},
}

return table.freeze(GameConfig)

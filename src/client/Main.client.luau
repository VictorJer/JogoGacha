-- Interface da Roleta 1 e consulta das cópias recebidas.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local remotes = ReplicatedStorage:WaitForChild("GachaRemotes")
local getState = remotes:WaitForChild("GetState")
local rollRequest = remotes:WaitForChild("RollRequest")

local gui = Instance.new("ScreenGui")
gui.Name = "GachaGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function create(className, properties, parent)
	local instance = Instance.new(className)
	for property, value in pairs(properties) do
		instance[property] = value
	end
	instance.Parent = parent
	return instance
end

local shell = create("Frame", {
	Name = "MainPanel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0.92, 0, 0.82, 0),
	BackgroundColor3 = Color3.fromRGB(24, 28, 40),
	BorderSizePixel = 0,
}, gui)
create("UISizeConstraint", { MinSize = Vector2.new(230, 300), MaxSize = Vector2.new(620, 620) }, shell)
create("UICorner", { CornerRadius = UDim.new(0, 14) }, shell)
create("UIPadding", {
	PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
	PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
}, shell)

local title = create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundTransparency = 1,
	Text = "Roleta 1",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 24,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
}, shell)

local balance = create("TextLabel", {
	Position = UDim2.new(0, 0, 0, 38), Size = UDim2.new(1, 0, 0, 28),
	BackgroundTransparency = 1, Text = "Saldo: carregando...",
	TextColor3 = Color3.fromRGB(170, 220, 190), TextSize = 17,
	Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
}, shell)

local tabRow = create("Frame", {
	Position = UDim2.new(0, 0, 0, 72), Size = UDim2.new(1, 0, 0, 42),
	BackgroundTransparency = 1,
}, shell)
local wheelTab = create("TextButton", {
	Size = UDim2.new(0.49, -3, 1, 0), Text = "Roleta",
	BackgroundColor3 = Color3.fromRGB(70, 91, 170), TextColor3 = Color3.new(1, 1, 1),
	TextSize = 16, Font = Enum.Font.GothamBold, BorderSizePixel = 0,
}, tabRow)
create("UICorner", { CornerRadius = UDim.new(0, 8) }, wheelTab)
local inventoryTab = create("TextButton", {
	Position = UDim2.new(0.51, 3, 0, 0), Size = UDim2.new(0.49, -3, 1, 0), Text = "Inventário",
	BackgroundColor3 = Color3.fromRGB(48, 54, 72), TextColor3 = Color3.new(1, 1, 1),
	TextSize = 16, Font = Enum.Font.GothamBold, BorderSizePixel = 0,
}, tabRow)
create("UICorner", { CornerRadius = UDim.new(0, 8) }, inventoryTab)

local content = create("Frame", {
	Position = UDim2.new(0, 0, 0, 124), Size = UDim2.new(1, 0, 1, -124),
	BackgroundTransparency = 1,
}, shell)
local wheelPanel = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, content)
local inventoryPanel = create("ScrollingFrame", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 6, CanvasSize = UDim2.new(),
	Visible = false,
}, content)
local inventoryLayout = create("UIListLayout", {
	Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
}, inventoryPanel)
inventoryLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	inventoryPanel.CanvasSize = UDim2.new(0, 0, 0, inventoryLayout.AbsoluteContentSize.Y + 8)
end)

local cost = create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1,
	TextColor3 = Color3.fromRGB(255, 222, 130), TextSize = 18,
	Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
}, wheelPanel)
local odds = create("ScrollingFrame", {
	Position = UDim2.new(0, 0, 0, 36), Size = UDim2.new(1, 0, 1, -142),
	BackgroundColor3 = Color3.fromRGB(33, 38, 53), BorderSizePixel = 0,
	ScrollBarThickness = 5, CanvasSize = UDim2.new(),
}, wheelPanel)
create("UICorner", { CornerRadius = UDim.new(0, 9) }, odds)
create("UIPadding", {
	PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
	PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
}, odds)
local oddsLayout = create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, odds)

for index, character in ipairs(GameConfig.Roll.Characters) do
	local chance = character.weight / GameConfig.Roll.TotalWeight * 100
	create("TextLabel", {
		Name = character.id, LayoutOrder = index, Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = string.format("%s  ·  %s  ·  %.2f%%", character.name, character.rarity, chance),
		TextColor3 = Color3.fromRGB(238, 239, 245), TextSize = 14,
		Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
	}, odds)
end
oddsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	odds.CanvasSize = UDim2.new(0, 0, 0, oddsLayout.AbsoluteContentSize.Y + 16)
end)

local resultLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -52),
	Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1,
	Text = "O resultado é definido pelo servidor.", TextColor3 = Color3.fromRGB(210, 215, 228),
	TextSize = 15, Font = Enum.Font.GothamMedium, TextWrapped = true,
}, wheelPanel)
local rollButton = create("TextButton", {
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
	Size = UDim2.new(1, 0, 0, 46), Text = "Confirmar giro",
	BackgroundColor3 = Color3.fromRGB(102, 75, 205), TextColor3 = Color3.new(1, 1, 1),
	TextSize = 17, Font = Enum.Font.GothamBold, BorderSizePixel = 0,
}, wheelPanel)
create("UICorner", { CornerRadius = UDim.new(0, 9) }, rollButton)

local state = nil
local requestPending = false
local pendingRequestId = nil

local function refreshTop()
	if not state then
		cost.Text = "Aguardando carregamento seguro do perfil..."
		rollButton.Active = false
		rollButton.AutoButtonColor = false
		return
	end
	balance.Text = string.format("Saldo: $%d", state.money)
	cost.Text = state.freeRollUsed and "Próximo giro: $75" or "Próximo giro: grátis"
	rollButton.Active = not requestPending
	rollButton.AutoButtonColor = not requestPending
	rollButton.BackgroundColor3 = requestPending and Color3.fromRGB(75, 77, 91) or Color3.fromRGB(102, 75, 205)
end

local function renderInventory()
	for _, child in ipairs(inventoryPanel:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	if not state or #state.inventory == 0 then
		create("TextLabel", {
			LayoutOrder = 1, Size = UDim2.new(1, -8, 0, 42), BackgroundTransparency = 1,
			Text = state and "Seu inventário está vazio." or "Perfil indisponível.",
			TextColor3 = Color3.fromRGB(205, 210, 224), TextSize = 16, Font = Enum.Font.Gotham,
		}, inventoryPanel)
	else
		for index, item in ipairs(state.inventory) do
			create("TextLabel", {
				LayoutOrder = index, Size = UDim2.new(1, -8, 0, 54),
				BackgroundColor3 = Color3.fromRGB(39, 46, 63), BorderSizePixel = 0,
				Text = string.format("#%d  %s  ·  %s\n$%d/s", item.itemId, item.name, item.rarity, item.incomePerSecond),
			TextColor3 = Color3.fromRGB(245, 245, 250), TextSize = 14,
			Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			}, inventoryPanel)
		end
	end
	local layout = inventoryPanel:FindFirstChildOfClass("UIListLayout")
	if layout then
		inventoryPanel.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
	end
end

wheelTab.Activated:Connect(function()
	wheelPanel.Visible = true
	inventoryPanel.Visible = false
	wheelTab.BackgroundColor3 = Color3.fromRGB(70, 91, 170)
	inventoryTab.BackgroundColor3 = Color3.fromRGB(48, 54, 72)
end)
inventoryTab.Activated:Connect(function()
	wheelPanel.Visible = false
	inventoryPanel.Visible = true
	wheelTab.BackgroundColor3 = Color3.fromRGB(48, 54, 72)
	inventoryTab.BackgroundColor3 = Color3.fromRGB(70, 91, 170)
	renderInventory()
end)

rollButton.Activated:Connect(function()
	if requestPending then
		return
	end
	if not state then
		resultLabel.Text = "Perfil ainda indisponível. Tente novamente em instantes."
		return
	end
	requestPending = true
	refreshTop()
	rollButton.Text = "Processando..."
	resultLabel.Text = "Salvando o giro com segurança..."
	pendingRequestId = pendingRequestId or HttpService:GenerateGUID(false)
	local ok, response = pcall(function()
		return rollRequest:InvokeServer(pendingRequestId)
	end)
	requestPending = false
	rollButton.Text = "Confirmar giro"
	if not ok or typeof(response) ~= "table" then
		resultLabel.Text = "Falha temporária. Nenhum resultado foi confirmado; tente novamente."
		refreshTop()
		return
	end
	pendingRequestId = nil
	if response.state and response.state.status == "ready" then
		state = response.state
	end
	refreshTop()
	if response.ok then
		local item = response.result
		resultLabel.Text = string.format("Você recebeu %s (%s)!", item.name, item.rarity)
	else
		local messages = {
			insufficient_funds = "Saldo insuficiente para o giro de $75.",
			profile_unavailable = "Perfil indisponível. Tente novamente mais tarde.",
			profile_save_failed = "Falha ao salvar. O giro não foi confirmado.",
			session_ownership_lost = "A sessão perdeu acesso ao perfil. Entre novamente.",
			lease_renewal_failed = "Não foi possível confirmar a sessão. Entre novamente.",
			duplicate = "Esta solicitação já foi processada.",
			busy = "Aguarde o processamento do giro anterior.",
		}
		resultLabel.Text = messages[response.code] or "Falha temporária. Nenhum giro foi confirmado."
	end
	renderInventory()
end)

refreshTop()
task.spawn(function()
	while gui.Parent do
		local ok, nextState = pcall(function()
			return getState:InvokeServer()
		end)
		if ok and typeof(nextState) == "table" and nextState.status == "ready" then
			state = nextState
			refreshTop()
			renderInventory()
			break
		elseif ok and typeof(nextState) == "table" and nextState.status == "unavailable" then
			resultLabel.Text = "Perfil indisponível; giros estão bloqueados."
			break
		end
		task.wait(1)
	end
end)

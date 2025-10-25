local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui", playerGui)
screenGui.Name = "HubInterface"
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 500, 0, 400)
mainFrame.Position = UDim2.new(0.5, -250, 0.5, -200)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.Active = true
mainFrame.Draggable = true

local closeBtn = Instance.new("TextButton", mainFrame)
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -35, 0, 5)
closeBtn.Text = "❌"
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 0, 0)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.MouseButton1Click:Connect(function()
    screenGui.Enabled = false
end)

local painelDireito = Instance.new("Frame", mainFrame)
painelDireito.Size = UDim2.new(1, -130, 1, -40)
painelDireito.Position = UDim2.new(0, 130, 0, 40)
painelDireito.BackgroundColor3 = Color3.fromRGB(35, 35, 35)

local itensSelecionados = {}
local marcadoresAtivos = {}
local listaAberta = {}

local nomeTraduzidoManual = {
    ["Candy"] = "🍬 Doce",
    ["Coin"] = "🪙 Moeda",
    ["LootItem"] = "🎁 Item de Saque",
    ["TreasureChest"] = "🧰 Baú de Tesouro"
}

local function traduzirNome(nomeOriginal)
    if nomeTraduzidoManual[nomeOriginal] then
        return nomeTraduzidoManual[nomeOriginal]
    end

    local nome = nomeOriginal:lower()
    local emoji, traducao = "📦", nomeOriginal

    if nome:match("egg") then emoji, traducao = "🥚", "Ovo"
    elseif nome:match("chest") or nome:match("box") then emoji, traducao = "🧰", "Baú"
    elseif nome:match("orb") or nome:match("sphere") then emoji, traducao = "🔮", "Orbe"
    elseif nome:match("crystal") or nome:match("gem") then emoji, traducao = "💎", "Cristal"
    elseif nome:match("pumpkin") then emoji, traducao = "🎃", "Abóbora"
    elseif nome:match("gift") then emoji, traducao = "🎁", "Presente"
    elseif nome:match("candy") then emoji, traducao = "🍬", "Doce"
    elseif nome:match("coin") then emoji, traducao = "🪙", "Moeda"
    elseif nome:match("key") then emoji, traducao = "🗝️", "Chave"
    elseif nome:match("tool") then emoji, traducao = "🔧", "Ferramenta"
    elseif nome:match("switch") then emoji, traducao = "🎚️", "Interruptor"
    elseif nome:match("status") then emoji, traducao = "📊", "Status"
    elseif nome:match("game") then emoji, traducao = "🎮", "Jogo"
    elseif nome:match("attachment") then emoji, traducao = "📎", "Anexo"
    end

    return emoji .. " " .. traducao
end

local blacklist = {
    "Prof.", "Dr.", "GoalTrigger", "Sala de Poder", "Objetivo",
    "Trigger", "NPC", "Model", "Halloween Decoration",
    "ThreeDTextObject", "GoalThing", "starting", "Visual", "industrial",
    "Gate", "note", "skip", "Door", "lever", "interruptor",
    "attachment", "status", "beams", "switch"
}

local function isBlacklisted(name)
    for _, bad in ipairs(blacklist) do
        if string.find(name:lower(), bad:lower()) then
            return true
        end
    end
    return false
end
local function atualizarLista()
    if listaAberta["Itens"] and listaAberta["Itens"]:IsA("ScrollingFrame") then
        listaAberta["Itens"]:Destroy()
        listaAberta["Itens"] = nil
        return
    end

    painelDireito:ClearAllChildren()

    -- Itens fixos que sempre aparecem no topo
    local itensFixos = {
        "Candy",
        "scrap"
    }

    -- Campo de pesquisa
    local campoPesquisa = Instance.new("TextBox", painelDireito)
    campoPesquisa.Size = UDim2.new(1, -20, 0, 30)
    campoPesquisa.Position = UDim2.new(0, 10, 0, 10)
    campoPesquisa.PlaceholderText = "🔍 Pesquisar item..."
    campoPesquisa.Text = ""
    campoPesquisa.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    campoPesquisa.TextColor3 = Color3.fromRGB(255, 255, 255)
    campoPesquisa.ClearTextOnFocus = false

    -- ScrollingFrame para os itens
    local scroll = Instance.new("ScrollingFrame", painelDireito)
    scroll.Size = UDim2.new(1, -20, 1, -90)
    scroll.Position = UDim2.new(0, 10, 0, 50)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.ScrollBarThickness = 6
    scroll.BackgroundTransparency = 1
    listaAberta["Itens"] = scroll

    local itemNamesSet = {}
    for _, container in ipairs({workspace, workspace:FindFirstChild("Loot"), workspace:FindFirstChild("Candy")}) do
        if container then
            for _, obj in ipairs(container:GetDescendants()) do
                if obj:IsA("Model") and obj.Name ~= "" and not isBlacklisted(obj.Name) then
                    itemNamesSet[obj.Name] = true
                end
            end
        end
    end

    local listaFiltrada = {}
    for name, _ in pairs(itemNamesSet) do
        table.insert(listaFiltrada, name)
    end

    local botoesItens = {}

    for i, name in ipairs(listaFiltrada) do
    local btn = Instance.new("TextButton", scroll)
    btn.Size = UDim2.new(1, -10, 0, 30)
    btn.Position = UDim2.new(0, 5, 0, (i - 1) * 35)
    btn.Text = "☐ " .. traduzirNome(name)

    local selecionado = false

    local function selecionar()
        btn.Text = "✅ " .. traduzirNome(name)
        btn.BackgroundColor3 = Color3.fromRGB(70, 100, 70)
        if not table.find(itensSelecionados, name) then
            table.insert(itensSelecionados, name)
        end

        for _, container in ipairs({workspace, workspace:FindFirstChild("Loot"), workspace:FindFirstChild("Candy")}) do
            if container then
                for _, obj in ipairs(container:GetDescendants()) do
                    if obj:IsA("Model") and obj.Name == name and obj.PrimaryPart and not marcadoresAtivos[obj] then
                        local billboard = Instance.new("BillboardGui", obj.PrimaryPart)
                        billboard.Size = UDim2.new(0, 100, 0, 40)
                        billboard.Adornee = obj.PrimaryPart
                        billboard.AlwaysOnTop = true
                        billboard.Name = "Marcador"

                        local label = Instance.new("TextLabel", billboard)
                        label.Size = UDim2.new(1, 0, 1, 0)
                        label.BackgroundTransparency = 1
                        label.Text = "📍 " .. traduzirNome(name)
                        label.TextColor3 = Color3.fromRGB(255, 255, 0)
                        label.TextScaled = true
                        label.Font = Enum.Font.SourceSansBold

                        marcadoresAtivos[obj] = billboard
                    end
                end
            end
        end
    end

    local function desmarcar()
        btn.Text = "☐ " .. traduzirNome(name)
        btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        for i, v in ipairs(itensSelecionados) do
            if v == name then
                table.remove(itensSelecionados, i)
                break
            end
        end

        for obj, gui in pairs(marcadoresAtivos) do
            if obj.Name == name and gui then
                gui:Destroy()
                marcadoresAtivos[obj] = nil
            end
        end
    end

    btn.MouseButton1Click:Connect(function()
        if table.find(itensFixos, name) then return end -- impede desmarcar fixos
        selecionado = not selecionado
        if selecionado then
            selecionar()
        else
            desmarcar()
        end
    end)

    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 18

    botoesItens[name] = btn

    -- Selecionar automaticamente se for item fixo
    if table.find(itensFixos, name) then
        selecionado = true
        selecionar()
    end
end
    -- Filtro de pesquisa com fixos no topo
    campoPesquisa:GetPropertyChangedSignal("Text"):Connect(function()
        local texto = campoPesquisa.Text:lower()
        local y = 0

        -- Mostrar itens fixos primeiro
        for _, name in ipairs(itensFixos) do
            local btn = botoesItens[name]
            if btn then
                btn.Visible = true
                btn.Position = UDim2.new(0, 5, 0, y)
                y = y + 35
            end
        end

        -- Mostrar itens filtrados depois
        for name, btn in pairs(botoesItens) do
            if not table.find(itensFixos, name) then
                local nomeTraduzido = traduzirNome(name):lower()
                if nomeTraduzido:find(texto) then
                    btn.Visible = true
                    btn.Position = UDim2.new(0, 5, 0, y)
                    y = y + 35
                else
                    btn.Visible = false
                end
            end
        end

        scroll.CanvasSize = UDim2.new(0, 0, 0, y)
    end)

    -- Botão de teleporte
    local teleportarBtn = Instance.new("TextButton", painelDireito)
    teleportarBtn.Size = UDim2.new(1, -20, 0, 30)
    teleportarBtn.Position = UDim2.new(0, 10, 1, -40)
    teleportarBtn.Text = "🚀 Teleportar para selecionado"
    teleportarBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 120)
    teleportarBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    teleportarBtn.Font = Enum.Font.SourceSansBold
    teleportarBtn.TextSize = 16

    teleportarBtn.MouseButton1Click:Connect(function()
        local humanoidRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if humanoidRoot and #itensSelecionados > 0 then
            for _, container in ipairs({workspace, workspace:FindFirstChild("Loot"), workspace:FindFirstChild("Candy")}) do
                if container then
                    for _, obj in ipairs(container:GetDescendants()) do
                        if obj:IsA("Model") and table.find(itensSelecionados, obj.Name) and obj.PrimaryPart then
                            humanoidRoot.CFrame = obj.PrimaryPart.CFrame + Vector3.new(0, 5, 0)
                            return
                        end
                    end
                end
            end
        end
    end)
end

-- Botão: Itens no mapa
local abrirBtn = Instance.new("TextButton", mainFrame)
abrirBtn.Size = UDim2.new(0, 120, 0, 30)
abrirBtn.Position = UDim2.new(0, 10, 0, 10)
abrirBtn.Text = "📦 Itens no mapa"
abrirBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
abrirBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
abrirBtn.Font = Enum.Font.SourceSansBold
abrirBtn.TextSize = 16
abrirBtn.MouseButton1Click:Connect(atualizarLista)

-- Botão: Velocidade
local velocidadeBtn = Instance.new("TextButton", mainFrame)
velocidadeBtn.Size = UDim2.new(0, 120, 0, 30)
velocidadeBtn.Position = UDim2.new(0, 10, 0, 50)
velocidadeBtn.Text = "🏃 Velocidade"
velocidadeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
velocidadeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
velocidadeBtn.Font = Enum.Font.SourceSansBold
velocidadeBtn.TextSize = 16

velocidadeBtn.MouseButton1Click:Connect(function()
    painelDireito:ClearAllChildren()

    local campo = Instance.new("TextBox", painelDireito)
    campo.Size = UDim2.new(0, 200, 0, 30)
    campo.Position = UDim2.new(0, 10, 0, 10)
    campo.PlaceholderText = "Digite a velocidade"
    campo.Text = ""
    campo.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    campo.TextColor3 = Color3.fromRGB(255, 255, 255)

    local toggle = Instance.new("TextButton", painelDireito)
    toggle.Size = UDim2.new(0, 200, 0, 30)
    toggle.Position = UDim2.new(0, 10, 0, 50)
    toggle.Text = "🏃 Ativar"
    toggle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    toggle.TextColor3 = Color3.fromRGB(255, 255, 255)

    local ativo = false
    toggle.MouseButton1Click:Connect(function()
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            ativo = not ativo
            if ativo then
                local valor = tonumber(campo.Text)
                if valor then
                    humanoid.WalkSpeed = valor
                    toggle.Text = "⏸️ Parar"
                end
            else
                humanoid.WalkSpeed = 16
                toggle.Text = "🏃 Ativar"
            end
        end
    end)
end)

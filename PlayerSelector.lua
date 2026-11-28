
return function(parent, context)
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer

    local selectedPlayer = nil
    local connections = {}
    local destroyed = false

    local GOLD = Color3.fromRGB(245, 205, 90)
    local DARK = Color3.fromRGB(36, 39, 48)
    local TEXT = Color3.fromRGB(250, 228, 160)

    local container = Instance.new("Frame")
    container.Size = UDim2.fromScale(1, 1)
    container.BackgroundTransparency = 1
    container.Parent = parent

    local selectedLabel = Instance.new("TextLabel")
    selectedLabel.Size = UDim2.new(1, 0, 0, 28)
    selectedLabel.BackgroundTransparency = 1
    selectedLabel.Text = "Selected: None"
    selectedLabel.TextColor3 = GOLD
    selectedLabel.Font = Enum.Font.GothamBold
    selectedLabel.TextSize = 13
    selectedLabel.Parent = container

    local list = Instance.new("ScrollingFrame")
    list.Position = UDim2.new(0, 0, 0, 34)
    list.Size = UDim2.new(1, 0, 1, -34)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 4
    list.CanvasSize = UDim2.new()
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = container

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.SortOrder = Enum.SortOrder.Name
    layout.Parent = list

    local function refresh()
        if destroyed then return end

        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end

        for _, target in ipairs(Players:GetPlayers()) do
            if target ~= LocalPlayer then
                local button = Instance.new("TextButton")
                button.Name = target.Name
                button.Size = UDim2.new(1, -6, 0, 38)
                button.BackgroundColor3 =
                    target == selectedPlayer and GOLD or DARK
                button.BorderSizePixel = 0
                button.Text = target.DisplayName .. "  (@" .. target.Name .. ")"
                button.TextColor3 =
                    target == selectedPlayer
                    and Color3.fromRGB(25, 27, 34)
                    or TEXT
                button.Font = Enum.Font.GothamMedium
                button.TextSize = 12
                button.Parent = list

                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 6)
                corner.Parent = button

                button.Activated:Connect(function()
                    selectedPlayer = target
                    selectedLabel.Text =
                        "Selected: " .. target.Name
                    refresh()
                end)
            end
        end
    end

    table.insert(connections,
        Players.PlayerAdded:Connect(refresh)
    )

    table.insert(connections,
        Players.PlayerRemoving:Connect(function(target)
            if selectedPlayer == target then
                selectedPlayer = nil
                selectedLabel.Text = "Selected: None"
            end
            refresh()
        end)
    )

    refresh()

    return {
        GetSelectedPlayer = function()
            return selectedPlayer
        end,

        Refresh = refresh,

        Destroy = function()
            destroyed = true

            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end

            container:Destroy()
        end
    }
end

local areas = {"ST", "LM", "BS", "GM", "Farm"}

local colW, btnH = 62, 22
local pad = 4
local frameW = pad + #areas * (colW + pad)
local frameH = 30 + 2 * (btnH + pad) + pad

local frame = CreateFrame("Frame", "WillsABCalloutsFrame", UIParent, "BasicFrameTemplateWithInset")
frame:SetSize(frameW, frameH)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()

local titleText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
titleText:SetPoint("TOP", frame, "TOP", 0, -5)
titleText:SetText("AB Callouts")

for i, area in ipairs(areas) do
    local x = pad + (i - 1) * (colW + pad)

    local btn = CreateFrame("Button", nil, frame, "GameMenuButtonTemplate")
    btn:SetSize(colW, btnH)
    btn:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -28)
    btn:SetText(area)
    btn:SetScript("OnClick", function()
        SendChatMessage(area, "INSTANCE_CHAT")
    end)

    local clr = CreateFrame("Button", nil, frame, "GameMenuButtonTemplate")
    clr:SetSize(colW, btnH)
    clr:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -28 - (btnH + pad))
    clr:SetText(area .. " clear")
    clr:SetScript("OnClick", function()
        SendChatMessage(area .. " clear", "INSTANCE_CHAT")
    end)
end

-- LibDBIcon minimap button
local ldb = LibStub("LibDataBroker-1.1"):NewDataObject("WillsABCallouts", {
    type = "launcher",
    text = "AB Callouts",
    icon = "Interface\\Icons\\inv_jewelry_amulet_07",
    OnClick = function(self, button)
        if frame:IsShown() then
            frame:Hide()
            WillsABCalloutsDB.shown = false
        else
            frame:Show()
            WillsABCalloutsDB.shown = true
        end
    end,
    OnTooltipShow = function(tooltip)
        tooltip:AddLine("Will's AB Callouts")
        tooltip:AddLine("Click to toggle.", 1, 1, 1)
        tooltip:AddLine("Drag to reposition.", 1, 1, 1)
    end,
})

local dbicon = LibStub("LibDBIcon-1.0")
local registered = false

local function InitDB()
    if not WillsABCalloutsDB then WillsABCalloutsDB = {} end
    if WillsABCalloutsDB.minimapPos == nil then WillsABCalloutsDB.minimapPos = 225 end
    if WillsABCalloutsDB.shown == nil then WillsABCalloutsDB.shown = true end
end

local function UpdateVisibility()
    local zone = GetRealZoneText()
    if zone == "Arathi Basin" then
        dbicon:Show("WillsABCallouts")
        if WillsABCalloutsDB.shown then
            frame:Show()
        end
    else
        dbicon:Hide("WillsABCallouts")
        frame:Hide()
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
eventFrame:SetScript("OnEvent", function()
    InitDB()
    if not registered then
        dbicon:Register("WillsABCallouts", ldb, WillsABCalloutsDB)
        registered = true
    end
    UpdateVisibility()
end)

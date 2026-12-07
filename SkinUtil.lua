local AddOnName, U = ...

local E = unpack(ElvUI)
local S = E:GetModule("Skins")

local GetItemQualityColor = C_Item.GetItemQualityColor or GetItemQualityColor

U.IsMainline = Armory.isMainline
U.IsRetail = Armory.isMainline and not Armory.isForever
U.IsForever = Armory.isForever
U.IsClassic = Armory.isClassic
U.IsVanilla = Armory.isVanilla
U.IsTBC = Armory.isTBC

U.TexCoords = { 0.1, 0.9, 0.1, 0.9 }

U.s = S
U.c = E

E.Libs.EP:RegisterPlugin(AddOnName)

local function BorderColor()
    return unpack(E.media.bordercolor)
end

function U.SkinButton(self, strip)
    S:HandleButton(self, strip)
end

function U.SkinScrollBar(self)
    S:HandleScrollBar(self)
end

function U.SkinTab(self)
    S:HandleTab(self)
end

function U.SkinTabs(frame)
    local i = 1
    while _G[frame:GetName().."Tab"..i] do
        U.SkinTab(_G[frame:GetName().."Tab"..i])
        i = i + 1
    end
end

-- Armory anchors its tabs again when a frame is shown; ElvUI's tabs need less overlap
function U.SpaceTabs(frame)
    local function Space()
        local i = 2
        while _G[frame:GetName().."Tab"..i] do
            local tab = _G[frame:GetName().."Tab"..i]
            local point, relativeTo, relativePoint, _, y = tab:GetPoint()
            if point == "LEFT" then
                tab:SetPoint(point, relativeTo, relativePoint, -5, y)
            end
            i = i + 1
        end
    end
    Space()
    frame:HookScript("OnShow", Space)
end

function U.SkinIcon(self, backdrop)
    S:HandleIcon(self, backdrop)
end

function U.SkinNextPrevButton(self)
    S:HandleNextPrevButton(self)
end

function U.SkinPlusMinButton(self, texture)
    local tex = self.GetNormalTexture and self:GetNormalTexture() or self
    if not tex then return end
    if not texture then
        texture = tex:GetTexture()
    end

    if type(texture) ~= "string" then
        if texture == 130821 then
            texture = "MinusButton"
        elseif texture == 130838 then
            texture = "PlusButton"
        else
            return
        end
    end

    tex:Size(15)
    tex:SetTexCoord(0, 1, 0, 1)

    if strfind(texture, "MinusButton") then
        tex:SetTexture(E.Media.Textures.MinusButton)
    elseif strfind(texture, "PlusButton") then
        tex:SetTexture(E.Media.Textures.PlusButton)
    else
        tex:SetTexture()
    end
end

function U.SkinEditBox(self)
    S:HandleEditBox(self)
end

function U.SkinDropDownBox(self, width)
    S:HandleDropDownBox(self, width, nil, true)
end

function U.SkinCheckBox(self)
    S:HandleCheckBox(self)
end

function U.SkinCloseButton(self)
    S:HandleCloseButton(self)
end

function U.SkinSliderFrame(self)
    S:HandleSliderFrame(self)
end

function U.SkinFrame(self)
    self:StripTextures(true)
    self:CreateBackdrop("Transparent")
end

function U.SkinTooltip(self)
    if self.NineSlice then self.NineSlice:SetAlpha(0) end
    self:SetTemplate("Transparent")
end

function U.SkinStatusBar(self)
    self:StripTextures(true)
    self:CreateBackdrop()
    self:SetStatusBarTexture(E.media.normTex)
end

-- Modern clients can reset the tex coords of an item button's icon whenever its texture is set,
-- so put the crop back after either call
function U.KeepIconCrop(icon)
    if icon.keepCrop then return end
    icon.keepCrop = true
    local left, right, top, bottom = unpack(U.TexCoords)
    hooksecurefunc(icon, "SetTexCoord", function(self, l, r, t, b)
        if l ~= left or r ~= right or t ~= top or b ~= bottom then
            self:SetTexCoord(left, right, top, bottom)
        end
    end)
    hooksecurefunc(icon, "SetTexture", function(self)
        self:SetTexCoord(left, right, top, bottom)
    end)
end

function U.SkinItemButton(button, icon)
    button:StripTextures()
    button:StyleButton()
    button:CreateBackdrop()
    icon:SetTexCoord(unpack(U.TexCoords))
    icon:SetInside()
    U.KeepIconCrop(icon)

    hooksecurefunc(button.IconBorder, "SetVertexColor", function(self, r, g, b)
        self:GetParent().backdrop:SetBackdropBorderColor(r, g, b)
        self:SetTexture("")
    end)
    hooksecurefunc(button.IconBorder, "Hide", function(self)
        self:GetParent().backdrop:SetBackdropBorderColor(BorderColor())
    end)
end

local function SetIconTexture(icon, ...)
    local arg1 = ...
    if (arg1 == 130764 or arg1 == "Interface\\Buttons\\UI-EmptySlot-Disabled") or (arg1 == 130841 or arg1 == "Interface\\Buttons\\UI-Quickslot2") then
        icon:SetTexture(nil)
    else
        icon:SetTexture(...)
        icon:SetTexCoord(unpack(U.TexCoords))
    end
end

function U.SkinInventoryButton(button)
    if button.inset then return end

    for i = 1, button:GetNumRegions() do
        local region = select(i, button:GetRegions())
        if region and region:GetObjectType() == "Texture" and region ~= button.searchOverlay and region ~= button.icon then
            region:SetTexture(nil)
        end
    end

    button.inset = CreateFrame("Button", nil, button)
    button.inset:SetTemplate("Default", true)
    button.inset:SetInside()
    button.inset:StyleButton()
    button.inset:SetScript("OnClick", function(self)
        local button = self:GetParent()
        button:GetScript("OnClick")(button)
    end)
    button.inset:SetScript("OnEnter", function(self)
        local button = self:GetParent()
        self.hover:Show()
        button:GetScript("OnEnter")(button)
    end)
    button.inset:SetScript("OnLeave", function(self)
        local button = self:GetParent()
        self.hover:Hide()
        button:GetScript("OnLeave")(button)
    end)

    button.inset.icon = button.inset:CreateTexture(nil, "BORDER")
    button.inset.icon:SetInside()
    SetIconTexture(button.inset.icon, button.icon:GetTexture())

    button.icon:Hide()
    button.icon.SetTexture = function(self, ...)
        local button = self:GetParent()
        SetIconTexture(button.inset.icon, ...)
    end

    if _G[button:GetName().."Count"] then
        _G[button:GetName().."Count"]:SetParent(button.inset)
    end
    button.searchOverlay:SetOutside(button.inset.icon)
    button.searchOverlay:SetParent(button.inset)
end

function U.ColorItemBorder(object, quality)
    local backdrop = object.backdrop or object
    if not backdrop.SetBackdropBorderColor then return end
    if quality and quality > 1 then
        local r, g, b = GetItemQualityColor(quality)
        backdrop:SetBackdropBorderColor(r, g, b)
    else
        backdrop:SetBackdropBorderColor(BorderColor())
    end
end

function U.SkinInventoryLine(object)
    object:SetHighlightFontObject(object:GetNormalFontObject())
    object:GetNormalTexture():SetTexCoord(unpack(U.TexCoords))
    object:GetNormalTexture():SetSize(14, 14)
    object:GetDisabledTexture():Height(14)
end

function U.SkinSearchBox(editBox, width)
    U.SkinEditBox(editBox)
    editBox:Size(width or editBox:GetWidth(), editBox:GetHeight() - 5)
end

function U.SkinArmoryFrame(frame, isSideFrame)
    local closeButton = _G[frame:GetName().."CloseButton"] or _G[frame:GetName():gsub("Frame", "CloseButton")] or frame.CloseButton
    local title = _G[frame:GetName().."TitleText"] or _G[frame:GetName():gsub("Frame", "TitleText")] or frame.TitleText
    U.SkinCloseButton(closeButton)
    U.SkinFrame(frame)
    frame:SetSize(338, 424)
    closeButton:Point("TOPRIGHT", frame, "TOPRIGHT", 3, 3)
    title:SetTextColor(1, 1, 1)
    title:ClearAllPoints()
    title:Point("TOP", frame, "TOP", 0, -3)
    if isSideFrame then
        frame:Point("TOPLEFT", ArmoryFrame, "TOPRIGHT", 45, 0)
    end
end

function U.HandleButtonHighlight(button, r, g, b)
    S:HandleButtonHighlight(button, r, g, b)
end

local function SkinOptionDropDownBox(f)
    local point, relativeTo, relativePoint, x, y = f.Label:GetPoint()
    f.Label:ClearAllPoints()
    f.Label:SetPoint(point, relativeTo, relativePoint, x + 8, y)
    U.SkinDropDownBox(f)
end

function U.SkinOptionsPanel(panel)
    for _, child in ipairs({ panel:GetChildren() }) do
        local objectType = child:GetObjectType()
        if objectType == "CheckButton" then
            U.SkinCheckBox(child)
        elseif objectType == "Slider" then
            U.SkinSliderFrame(child)
        elseif objectType == "EditBox" then
            U.SkinEditBox(child)
            child:Height(child:GetHeight() - 5)
        elseif objectType == "Button" then
            U.SkinButton(child)
        elseif objectType == "Frame" then
            local name = child:GetName()
            if child.Label and name and _G[name.."Button"] then
                SkinOptionDropDownBox(child)
            elseif not child.Swatch then
                U.SkinOptionsPanel(child)
            end
        end
    end
end

-- Create the database and default settings
QuickDeleteDB = QuickDeleteDB or { mode = 1 }

local panel = CreateFrame("Frame", "QuickDeleteOptionsPanel", UIParent)
panel.name = "QuickDelete"

local modes = {
    { text = "Original (Type DELETE)", value = 1 },
    { text = "Simple Popup (Yes/No)", value = 2 },
    { text = "No Popup (Instant Delete)", value = 3 },
}

local function ApplySettings()
    local mode = QuickDeleteDB.mode

    if mode == 1 then
        -- Restore original Blizzard behavior
        StaticPopupDialogs["DELETE_GOOD_ITEM"].hasEditBox = 1
        StaticPopupDialogs["DELETE_GOOD_ITEM"].text = DELETE_GOOD_ITEM_TEXT
        StaticPopupDialogs["DELETE_GOOD_ITEM"].enterClicksFirstButton = nil
        StaticPopupDialogs["DELETE_GOOD_ITEM"].OnShow = nil
        StaticPopupDialogs["DELETE_GOOD_ITEM"].OnAccept = function(self)
            DeleteCursorItem() -- 
        end
    
    elseif mode == 2 then
        -- Simple Popup (Yes/No)
        StaticPopupDialogs["DELETE_GOOD_ITEM"].hasEditBox = nil
        StaticPopupDialogs["DELETE_GOOD_ITEM"].enterClicksFirstButton = true
        
        -- Remove the "Type DELETE" text and just ask to confirm item name
        StaticPopupDialogs["DELETE_GOOD_ITEM"].text = "Are you sure you want to destroy %s?"
        
        -- FIX: Use the 'self' argument to enable the button instead of getglobal
        StaticPopupDialogs["DELETE_GOOD_ITEM"].OnShow = function(self)
            self.button1:Enable() 
        end
        
        StaticPopupDialogs["DELETE_GOOD_ITEM"].OnAccept = function(self)
            DeleteCursorItem() -- 
        end

    elseif mode == 3 then
        -- No Popup: Skip the window entirely
        if not QuickDeleteHooked then
            hooksecurefunc("StaticPopup_Show", function(which)
                if (which == "DELETE_GOOD_ITEM" or which == "DELETE_ITEM") and QuickDeleteDB.mode == 3 then
                    DeleteCursorItem() -- 
                    StaticPopup_Hide(which)
                end
            end)
            QuickDeleteHooked = true
        end
    end
end

-- Dropdown Menu Logic
local function DropDown_OnClick(self)
    UIDropDownMenu_SetSelectedValue(QuickDeleteDropDown, self.value)
    QuickDeleteDB.mode = self.value
    ApplySettings()
    print("|cff00ff00QuickDelete:|r Mode changed. Please /reload to see text changes.")
end

local function DropDown_Initialize(self, level)
    local info = UIDropDownMenu_CreateInfo()
    for _, item in ipairs(modes) do
        info.text = item.text
        info.value = item.value
        info.func = DropDown_OnClick
        info.checked = (item.value == QuickDeleteDB.mode)
        UIDropDownMenu_AddButton(info, level)
    end
end

-- UI Construction
panel:SetScript("OnEvent", function(self, event, addon)
    if addon == "QuickDelete" then
        local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
        title:SetPoint("TOPLEFT", 16, -16)
        title:SetText("QuickDelete Settings")

        local label = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        label:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -20)
        label:SetText("Select Deletion Mode:")

        local dropDown = CreateFrame("Frame", "QuickDeleteDropDown", panel, "UIDropDownMenuTemplate")
        dropDown:SetPoint("TOPLEFT", label, "BOTTOMLEFT", -15, -10)
        UIDropDownMenu_SetWidth(dropDown, 200)
        UIDropDownMenu_Initialize(dropDown, DropDown_Initialize)
        UIDropDownMenu_SetSelectedValue(dropDown, QuickDeleteDB.mode)
        
        ApplySettings()
    end
end)

panel:RegisterEvent("ADDON_LOADED")
InterfaceOptions_AddCategory(panel)
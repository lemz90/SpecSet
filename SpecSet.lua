-- SpecSet: equip a native Equipment Manager set when the active talent spec group changes.
-- Assignments are stored per character as { [specGroupIndex] = equipmentSetID }.

local ADDON_NAME = ...;

local L = {
	EQUIPMENT_SET = "Equipment Set",
	NO_SET = "No Equipment Set",
	TOOLTIP = "Equipped automatically when this specialization becomes active.",
	NO_SETS_TOOLTIP = "Create an equipment set in the Equipment Manager (Character window) first.",
	DEFERRED = "Equipment set \"%s\" will be equipped after combat.",
	MISSING = "The equipment set assigned to your %s specialization no longer exists.",
	FAILED = "Couldn't equip \"%s\". Some items may be missing.",
};

local SPEC_LABELS = { DUAL_SPEC_PRIMARY or "Primary", DUAL_SPEC_SECONDARY or "Secondary" };

-- Equipment set IDs start at 0, so "None" needs a value no set can have.
local NO_SET_ID = -1;

local db;
local dropdown;
local dropdownIcon;
local eventFrame = CreateFrame("Frame");

local function Print(fmt, ...)
	local msg = fmt:format(...);
	DEFAULT_CHAT_FRAME:AddMessage(NORMAL_FONT_COLOR:WrapTextInColorCode("SpecSet: ") .. msg);
end

local function GetSetInfo(setID)
	if not setID then
		return nil;
	end
	local name, icon, _, isEquipped = C_EquipmentSet.GetEquipmentSetInfo(setID);
	if name then
		return name, icon, isEquipped;
	end
end

local function GetAssignedSet(specGroup)
	return db and db[specGroup];
end

local function SetAssignedSet(specGroup, setID)
	db[specGroup] = setID;
end

-- Drop assignments whose set was deleted. Renames need no handling since IDs are stable.
-- An empty list is never treated as authoritative, so a late-loading set list can't wipe
-- assignments; a stale ID is still caught when it's next equipped.
local function PruneMissingSets()
	if C_EquipmentSet.GetNumEquipmentSets() == 0 then
		return;
	end
	for specGroup, setID in pairs(db) do
		if not GetSetInfo(setID) then
			db[specGroup] = nil;
		end
	end
end

-- Retry events are only registered while a swap is waiting on combat or on locked items.
local function SetPending(pending)
	if pending then
		eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED");
		eventFrame:RegisterEvent("ITEM_UNLOCKED");
	else
		eventFrame:UnregisterEvent("PLAYER_REGEN_ENABLED");
		eventFrame:UnregisterEvent("ITEM_UNLOCKED");
	end
end

local function EquipForActiveSpec()
	SetPending(false);
	local specGroup = C_SpecializationInfo.GetActiveSpecGroup();
	local setID = GetAssignedSet(specGroup);
	if not setID then
		return;
	end

	local name, _, isEquipped = GetSetInfo(setID);
	if not name then
		SetAssignedSet(specGroup, nil);
		Print(L.MISSING, SPEC_LABELS[specGroup] or specGroup);
		return;
	end
	if isEquipped then
		return;
	end

	if InCombatLockdown() then
		SetPending(true);
		Print(L.DEFERRED, name);
		return;
	end

	-- An item mid-move or mid-trade would make the swap fail partway.
	if C_EquipmentSet.EquipmentSetContainsLockedItems(setID) then
		SetPending(true);
		return;
	end

	if not C_EquipmentSet.UseEquipmentSet(setID) then
		Print(L.FAILED, name);
	end
end

-- Talent window integration -------------------------------------------------

local function SetText(setID)
	local name, icon = GetSetInfo(setID);
	if name then
		return CreateSimpleTextureMarkup(icon, 16, 16) .. " " .. name;
	end
	return DISABLED_FONT_COLOR:WrapTextInColorCode(L.NO_SET);
end

local function GetViewedSpecGroup(talentsFrame)
	-- Forever's talent tab IDs are the spec group indices (see ClassTalentsFrameMixin:SetTab).
	return talentsFrame:GetTab();
end

local function RefreshDropdown()
	if not dropdown then
		return;
	end
	local talentsFrame = dropdown:GetParent();
	local shown = GetNumSpecGroups() > 1 and not talentsFrame:IsInspecting();
	dropdown:SetShown(shown);
	if shown then
		-- Grayed out until there's a set to pick; EQUIPMENT_SETS_CHANGED re-enables it.
		local hasSets = C_EquipmentSet.GetNumEquipmentSets() > 0;
		dropdown:SetEnabled(hasSets);
		if dropdownIcon then
			dropdownIcon:SetDesaturated(not hasSets);
		end
		dropdown:GenerateMenu();
	end
end

local function CreateDropdown(talentsFrame)
	dropdown = CreateFrame("DropdownButton", nil, talentsFrame, "WowStyle1DropdownTemplate");
	dropdown:SetSize(180, 25);
	dropdown:SetFrameLevel(1010);

	-- The Character window's Equipment Manager tab icon marks what the dropdown is for. It's a
	-- child of the dropdown, so it hides along with it.
	local prefixWidth = 0;
	local tab = PAPERDOLL_SIDEBARTAB_EQUIPMENTMANAGER;
	if tab and tab.icon and tab.texCoords then
		dropdownIcon = dropdown:CreateTexture(nil, "ARTWORK");
		dropdownIcon:SetSize(22, 22);
		dropdownIcon:SetTexture(tab.icon);
		dropdownIcon:SetTexCoord(unpack(tab.texCoords));
		dropdownIcon:SetPoint("RIGHT", dropdown, "LEFT", -8, 0);
		prefixWidth = 30;
	end

	-- The slot Blizzard reserves for the (hidden on Forever) loadout dropdown, icon first.
	dropdown:SetPoint("BOTTOMLEFT", talentsFrame.Background, "BOTTOMLEFT", 48 + prefixWidth, 6);

	dropdown:SetSelectionText(function()
		return SetText(GetAssignedSet(GetViewedSpecGroup(talentsFrame)));
	end);

	dropdown:SetupMenu(function(_, rootDescription)
		rootDescription:SetTag("MENU_SPECSET_EQUIPMENT_SET");

		-- Read the viewed tab at click time, never from when the menu was built.
		local function IsSelected(setID)
			return (GetAssignedSet(GetViewedSpecGroup(talentsFrame)) or NO_SET_ID) == setID;
		end
		local function SetSelected(setID)
			SetAssignedSet(GetViewedSpecGroup(talentsFrame), setID ~= NO_SET_ID and setID or nil);
		end

		rootDescription:CreateRadio(NONE, IsSelected, SetSelected, NO_SET_ID);

		-- Same order as the Equipment Manager pane.
		for _, setID in ipairs(C_EquipmentSet.GetEquipmentSetIDs()) do
			if GetSetInfo(setID) then
				rootDescription:CreateRadio(SetText(setID), IsSelected, SetSelected, setID);
			end
		end
	end);

	-- Keep the tooltip working while disabled, so it can explain why.
	dropdown:SetMotionScriptsWhileDisabled(true);
	dropdown:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip_SetTitle(GameTooltip, L.EQUIPMENT_SET);
		if self:IsEnabled() then
			GameTooltip_AddNormalLine(GameTooltip, L.TOOLTIP);
		else
			GameTooltip_AddErrorLine(GameTooltip, L.NO_SETS_TOOLTIP);
		end
		GameTooltip:Show();
	end);
	dropdown:HookScript("OnLeave", GameTooltip_Hide);

	-- Post-hooks only; Blizzard's functions run unmodified.
	-- Tab clicks reach talentsFrame:SetTab through a closure captured at load, so a hook there
	-- never fires; every tab change does end in the tab system's SetTabVisuallySelected.
	hooksecurefunc(talentsFrame.TabSystem, "SetTabVisuallySelected", RefreshDropdown);
	hooksecurefunc(talentsFrame, "UpdateTabs", RefreshDropdown);
	hooksecurefunc(talentsFrame, "UpdateInspecting", RefreshDropdown);
	talentsFrame:HookScript("OnShow", RefreshDropdown);

	RefreshDropdown();
end

-- Events --------------------------------------------------------------------

eventFrame:RegisterEvent("ADDON_LOADED");
eventFrame:SetScript("OnEvent", function(self, event, ...)
	if event == "ADDON_LOADED" then
		if ... ~= ADDON_NAME then
			return;
		end
		self:UnregisterEvent("ADDON_LOADED");
		SpecSetDB = SpecSetDB or {};
		db = SpecSetDB;

		self:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED");
		self:RegisterEvent("EQUIPMENT_SETS_CHANGED");

		EventUtil.ContinueOnAddOnLoaded("Blizzard_PlayerSpells", function()
			CreateDropdown(PlayerSpellsFrame.TalentsFrame);
		end);
	elseif event == "ACTIVE_TALENT_GROUP_CHANGED" then
		local curr, prev = ...;
		if curr ~= prev then
			EquipForActiveSpec();
		end
		RefreshDropdown();
	elseif event == "PLAYER_REGEN_ENABLED" or event == "ITEM_UNLOCKED" then
		EquipForActiveSpec();
	elseif event == "EQUIPMENT_SETS_CHANGED" then
		PruneMissingSets();
		RefreshDropdown();
	end
end);

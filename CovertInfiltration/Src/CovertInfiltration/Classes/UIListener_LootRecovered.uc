class UIListener_LootRecovered extends UIScreenListener;

var localized string strVIPsHeader;

event OnInit (UIScreen Screen)
{
	local UIInventory_LootRecovered LootScreen;
	local XComGameState_BattleData BattleData;
	local XComGameState_MissionSite MissionState;
	local XComGameState_Unit UnitState;
	local UIInventory_HeaderListItem HeaderItem;
	local StateObjectReference UnitRef;
	local XComGameStateHistory History;

	LootScreen = UIInventory_LootRecovered(Screen);

	if (LootScreen == none)
	{
		return;
	}

	History = `XCOMHISTORY;
	BattleData = XComGameState_BattleData(History.GetSingleGameStateObjectForClass(class'XComGameState_BattleData'));
	MissionState = XComGameState_MissionSite(History.GetGameStateForObjectID(`XCOMHQ.MissionRef.ObjectID));

	if (BattleData == none || MissionState == none || BattleData.RewardUnits.Length < 2)
	{
		return;
	}

	HeaderItem = LootScreen.Spawn(class'UIInventory_HeaderListItem', LootScreen.List.ItemContainer);
	HeaderItem.InitHeaderItem(class'UIUtilities_Image'.const.EventQueue_Staff, strVIPsHeader);
	HeaderItem.DisableNavigation();

	foreach BattleData.RewardUnits(UnitRef)
	{
		UnitState = XComGameState_Unit(History.GetGameStateForObjectID(UnitRef.ObjectID));

		if (UnitState != none)
		{
			AddVIPItem(LootScreen, MissionState, UnitState);
		}
	}

	LootScreen.SetCategory("");
}

static protected function AddVIPItem (UIInventory_LootRecovered LootScreen, XComGameState_MissionSite MissionState, XComGameState_Unit UnitState)
{
	local UIInventory_VIPListItem_CI VIPItem;
	local EVIPStatus VIPStatus;
	local string StatusLabel;
	local EUIState StatusColor;
	local string VIPIcon;
	local string VIPName;
	local bool IsDarkVIP;

	VIPStatus = EVIPStatus(MissionState.GetRewardVIPStatus(UnitState));
	IsDarkVIP = UnitState.GetMyTemplateName() == 'HostileVIPCivilian';

	if (UnitState.IsEngineer() || UnitState.GetMyTemplateName() == 'Engineer_VIP')
	{
		VIPIcon = class'UIUtilities_Image'.const.EventQueue_Engineer;
	}
	else if (UnitState.IsScientist() || UnitState.GetMyTemplateName() == 'Scientist_VIP')
	{
		VIPIcon = class'UIUtilities_Image'.const.EventQueue_Science;
	}
	else if (IsDarkVIP)
	{
		VIPIcon = class'UIUtilities_Image'.const.EventQueue_Advent;
	}

	if (VIPStatus == eVIPStatus_Awarded || VIPStatus == eVIPStatus_Recovered)
	{
		StatusColor = eUIState_Good;
	}
	else
	{
		StatusColor = eUIState_Bad;
	}

	if (IsDarkVIP)
	{
		StatusLabel = class'UIInventory_VIPRecovered'.default.m_strEnemyVIPStatus[VIPStatus];
	}
	else
	{
		StatusLabel = class'UIInventory_VIPRecovered'.default.m_strVIPStatus[VIPStatus];
	}

	if (VIPIcon != "")
	{
		VIPName = class'UIUtilities_Text'.static.InjectImage(VIPIcon, 24, 24);
	}

	VIPName $= UnitState.GetFullName();

	VIPItem = LootScreen.Spawn(class'UIInventory_VIPListItem_CI', LootScreen.List.ItemContainer);
	VIPItem.InitVIPListItem(
		class'UIUtilities_Text'.static.GetSizedText(VIPName, 24),
		class'UIUtilities_Text'.static.GetColoredText(StatusLabel, StatusColor)
	);
}

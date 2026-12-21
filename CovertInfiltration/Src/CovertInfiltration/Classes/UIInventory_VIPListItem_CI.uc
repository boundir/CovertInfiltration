class UIInventory_VIPListItem_CI extends UIInventory_ListItem;

var string VIPName;
var string VIPStatus;

simulated function InitVIPListItem (string InitName, string InitStatus)
{
	VIPName = InitName;
	VIPStatus = InitStatus;

	InitListItem();

	RealizeDisabledState();
	RealizeBadState();
	RealizeAttentionState();
	RealizeGoodState();
}

simulated function PopulateData (optional bool bRealizeDisabled)
{
	MC.BeginFunctionOp("populateData");
	MC.QueueString(VIPName);
	MC.QueueString(VIPStatus);
	MC.EndOp();
}

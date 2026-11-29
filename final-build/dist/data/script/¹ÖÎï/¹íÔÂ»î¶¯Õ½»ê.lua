--description: 狰狞-异人主线任务
--author: yichuan
--date:2004/8/2

function OnDeath(npcindex)
	local i=GetTask(824)
	if (tostring(i)==tostring(npcindex)) then
		AddNormalItem(3,86,0,1,0,0,0)
		TopMessage("B筺 nh薾 頲 <color=green>m秐h tranh b竧 qu竔<color>.")
	end
	DelNpc(npcindex)
end;

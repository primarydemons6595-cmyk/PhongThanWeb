--description: 远古战场奖励
--author: 黄亮
--date: 3.31

function OnTimer()
	State = GetGlobalValue(5) ; -- 判断任务是否进行中
	if (2 ~= State) then
		do return end;
	end;
	idx = SubWorldID2Idx(71); -- 确保地图在这台服务器
	if (-1 == idx) then 
		do return end;
	end;
	SubWorld = idx; -- 任务开启必需的变量
	SetFightState(1);
	RunMission(5);
end;

function no()
		CloseDialog()
end;
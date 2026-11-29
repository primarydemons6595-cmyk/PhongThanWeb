--description: 远古战场冷却时间
--author: 黄亮
--date: 3.31

function OnTimer()

	State = GetGlobalValue(5) ; -- 判断任务是否进行中
	if (State == 0) then
		do return end;
	end;
	CloseMission(5);
end;

function no()
	CloseDialog()
end;
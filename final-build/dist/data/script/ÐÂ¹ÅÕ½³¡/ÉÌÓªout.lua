--description: 远古战场
--author: 余金
--date: 3.31

function  main()
	idx = SubWorldID2Idx(71); -- 确保地图在这台服务器
	if (-1 == idx) then 
		do return end;
	end;
	SubWorld = idx; -- 任务开启必需的变量
	if(	1~=GetGlobalValue(5))then
		local i=random(1,3)
		if (i==1)then
			SetPos(1477,3219)
		elseif (i==2)then
			SetPos(1481,3259)
		elseif (i==3)then
			SetPos(1500,3233)
		end;
		Msg2Player("B筺  v祇 tr薾 a phe Thng.")
		SetFightState(1)
		SetPunish(0)
	end;
end;


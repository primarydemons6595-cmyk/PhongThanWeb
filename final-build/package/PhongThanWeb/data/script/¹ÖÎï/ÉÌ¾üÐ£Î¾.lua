--description: …Ãæ¸Ω´æ¸
--author: yichuan
--date:2004/8/2

function OnDeath()
	UTask_Druid = GetTask(2);
	if  (GetPlayerType()==2)  and  (GetLevel()>=25)  and  (UTask_Druid == 21) then
			Msg2Player("ß∑ di÷t trı t≠Ìng qu©n Th≠¨ng ph„ng h·a.")
			SetTask(2,22)
			TaskNote(29,8)
	end;
end;

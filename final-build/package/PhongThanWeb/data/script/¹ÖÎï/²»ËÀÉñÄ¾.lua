--description: ²»ËÀÉñÄ¾
--author: yichuan
--date:2004/8/2

function OnDeath()
	UTask_Wizard = GetTask(1);
	if  (GetPlayerType()==1)  and  (GetLevel()>=35)  and  (UTask_Wizard == 32) then
			AddEventItem(2)
			Msg2Player("LÊy ®­îc thÇn méc, quay vÒ t×m Hå Hû MÞ.")
			SetTask(1,33)
			TaskNote(28,18)
	end;
end;

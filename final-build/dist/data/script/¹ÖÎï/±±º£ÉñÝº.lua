--description: ±±º£ÉñÝº
--author: yichuan
--date:2004/8/2

function OnDeath()
	UTask_Wizard = GetTask(1);
	if  (GetPlayerType()==1)  and  (GetLevel()>=25)  and  (UTask_Wizard == 22) then
			AddEventItem(1)
			Msg2Player("B¾t ®­îc ThÇn Oanh ®em vÒ giao cho Thæ Hµnh T«n.")
			SetTask(1,23)
			TaskNote(28,13)
	end;
end;

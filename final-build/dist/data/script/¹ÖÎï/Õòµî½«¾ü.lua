--description:Õòµî½«¾ü
--author: yichuan
--date: 2004/7/13

function OnDeath(sel)
	UTask_Knight = GetTask(3);
	if(UTask_Knight==25)then
		AddEventItem(12)
		SetTask(3,26)
		Msg2Player("LÊy ®­îc Ên tÝn.")
		TaskNote(27,10)
	end;
end;
	

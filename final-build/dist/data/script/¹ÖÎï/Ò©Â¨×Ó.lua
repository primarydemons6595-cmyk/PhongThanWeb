--description:Ò©¹Þ×Ó
--author: yichuan
--date: 2004/7/8

function OnDeath()
	UTask_xq_0=GetTask(50);
	if(UTask_xq_0==2)then
				AddEventItem(38)
				SetTask(50,3)
				Msg2Player("NhËn ®­îc Huyªn th¶o.")
				TaskNote(21,1)
	end;
end;

--description: ¾ŞÊŞ-ÈÎÎñ¹ÖÎï
--author: yichuan
--date: 2004/6/29

function OnDeath()
	UTask_24 = GetTask(34);
	if (UTask_24==3)  and  (GetPlayerType()==2) then
		Msg2Player("DiÖt ®­îc §éc Lam qu¸i lÊy l¹i l­¬ng thùc.")
		TaskNote(16,3)
		AddEventItem(30)
		SetTask(34,4)
	end;
end;

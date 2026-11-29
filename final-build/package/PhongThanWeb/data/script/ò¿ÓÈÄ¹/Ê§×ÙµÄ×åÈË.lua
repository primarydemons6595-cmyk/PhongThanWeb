--description: Ê§×ÙµÄ×åÈË-Ãç½®
--author: yichuan
--date: 2004/6/29

function main(sel)
	tasks = 
	{
		{"Cøu TÕ","renwu1";show=0}
	}
	UTask_24 = GetTask(34);
	if (UTask_24==4)  and (HaveEventItem(30)>=1) then
			tasks[1].show=1;
	end;
	if (UTask_24==2)  and (GetPlayerType()==2) then
			tasks[1].show=1;
	end;
	SayTask(10169,tasks)
end;

function   renwu1()
	UTask_24 = GetTask(34);
	if (UTask_24==4)  and (HaveEventItem(30)>=1) then
			Talk(1,"no",10170)
			Msg2Player("Giao thøc ¨n cho H×nh Thiªn.")
			TaskNote(16,4)
			SetTask(34,5)
	end;

	if (UTask_24==2)  and (GetPlayerType()==2) then
			Talk(3,"shizong",10171,10172,10173)
	end;
end;

function shizong()
		Talk(3,"no",10174,10175,10176)
		Msg2Player("GiÕt chÕt §éc Lam qu¸i, ®o¹t l¹i thøc ¨n cña DÞ nh©n.")
		TaskNote(16,2)
		SetTask(34,3)
end;

function no()
		CloseDialog()
end;

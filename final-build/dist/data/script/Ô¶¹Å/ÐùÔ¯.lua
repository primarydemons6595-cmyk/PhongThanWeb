--description: ÐùÔ¯-ÒìÈËÖ÷ÏßÈÎÎñ
--author: yichuan
--date:2004/7/29

function main()
	tasks = 
	{
		{"ThÇn Dô KÝnh","renwu1";show=0}
	}
	UTask_Wizard = GetTask(1);
	if(GetTask(905)~=6)and(GetTask(905)~=7)and(GetTask(905)~=8)and(GetTask(905)~=9)and(HaveIBBuff(217)~=0)then
				shengxian()
	else
		if  (GetPlayerType()==1)  and(GetLevel()>=55)  and  (UTask_Wizard == 52) and  (HaveEventItem(4)>=1)then
				tasks[1].show=1;
		end;
		if  (GetPlayerType()==1)  and  (GetLevel()>=55)  and  (UTask_Wizard == 50)then
				tasks[1].show=1;
		end;
		SayTask(10611,tasks)
	end
end;

function shengxian()
	SetTask(905,GetTask(905)+5)
	TaskNote(47,GetTask(905)-1)
	TopMessage("§­îc <color=green>Hiªn Viªn<color> chØ dÉn")
	Talk(1,"no",10611)
end

function  renwu1()
	UTask_Wizard = GetTask(1);
	if  (GetPlayerType()==1)  and(GetLevel()>=55)  and  (UTask_Wizard == 52) and  (HaveEventItem(4)>=1)then
			Talk(2,"yes_4",10612,10613)
	end;
	if  (GetPlayerType()==1)  and  (GetLevel()>=55)  and  (UTask_Wizard == 50)then
			Talk(2,"yes_1",10614,10615)
	end;
end;

function yes_1()	
		Talk(1,"yes_2",10616)
end;

function yes_2()
		MsgBox(10617,"yes_3","no")
end;

function yes_3()
		Talk(1,"no",10618)
		SetTask(1,51)
		Msg2Player("§Õn Khæn Tiªn Cung t×m diÖt Tr¹nh Nanh thÇn thó.")
		TaskNote(28,24)
end;

function yes_4()
		Talk(1,"no",10619)
		SetTask(1,60)
		Msg2Player("Gióp Hiªn Viªn b¶o qu¶n ThÇn Dô KÝnh. NhËn phÇn th­ëng mét viªn b¶o th¹ch vµ mét ph¸p b¶o cÊp 50.")
		AddNormalItem(3,41,0,1,0,0)
		local n=random(10,13)
		AddNormalItem(0,4,n,1,0,0)
		TaskNote(28,26)
end;

function  no()
		CloseDialog()
end;

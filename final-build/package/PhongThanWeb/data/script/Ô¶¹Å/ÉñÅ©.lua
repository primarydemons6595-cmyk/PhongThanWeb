--description: ÉñÅ©-Òì?Ö÷Ïß?Îñ
--author: yichuan
--date:2004/7/29

function main()
	tasks = 
	{
		{"ThÇn Dô KÝnh","renwu1";show=0},
	}
		if(GetTask(905)~=2)and(GetTask(905)~=4)and(GetTask(905)~=7)and(GetTask(905)~=9)and(HaveIBBuff(217)~=0)then
				shengxian()
		else
			UTask_knight = GetTask(3);
			if  (GetPlayerType()==0)  and  (GetLevel()>=55)  and  (UTask_knight == 52) and  (HaveEventItem(4)>=1)then
					tasks[1].show=1;
			end;	
			if  (GetPlayerType()==0) and (GetLevel()>=55)  and  (UTask_knight == 50)then
					tasks[1].show=1;
			end;
			SayTask(10601,tasks)
		end
end;

function shengxian()
	SetTask(905,GetTask(905)+1)
	TaskNote(47,GetTask(905)-1)
	TopMessage("§­îc <color=green>ThÇn N«ng<color> chØ dÉn")
	Talk(2,"no",10601,10602)
end

function  renwu1()
		UTask_knight = GetTask(3);
		if  (GetPlayerType()==0)  and  (GetLevel()>=55)  and  (UTask_knight == 52) and  (HaveEventItem(4)>=1)then
				Talk(2,"yes_4",10602,10603)
		end;
		if  (GetPlayerType()==0) and (GetLevel()>=55)  and  (UTask_knight == 50)then
				Talk(2,"yes_1",10604,10605)
		end;
end;

function yes_1()	
		Talk(1,"yes_2",10606)
end;

function yes_2()
		MsgBox(10607,"yes_3","no")
end;

function yes_3()
		Talk(1,"no",10608)
		SetTask(3,51)
		Msg2Player("§Ó b¶o vÖ téc ThÇn N«ng ®ång ý khiªu chiÕn Tr¹nh Nanh thÇn thó ë Khæn Tiªn Cung.")
		TaskNote(27,20)
end;

function yes_4()
		Talk(1,"no",10609)
		Msg2Player("Gióp Hiªn Viªn b¶o qu¶n ThÇn Dô KÝnh. NhËn phÇn th­ëng mét viªn b¶o th¹ch vµ mét ph¸p b¶o cÊp 50.")
		AddNormalItem(3,41,0,1,0,0)
		local n=random(10,13)
		AddNormalItem(0,4,n,1,0,0)
		SetTask(3,60)
		TaskNote(27,22)
end;

function  no()
		CloseDialog()
end;

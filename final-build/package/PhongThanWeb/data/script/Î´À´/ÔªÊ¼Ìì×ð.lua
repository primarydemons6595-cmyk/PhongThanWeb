--description: ÔªÊ¼Ìì×ð-Ö÷Ïß?Îñ
--author: yichuan
--date:2004/5/8

function main()
	tasks = 
	{
		{"Cæ Kim","renwu1";show=0}
	}
	UTask_Wizard = GetTask(1);
	UTask_Knight = GetTask(3);
	UTask_Druid = GetTask(2);
	if  (GetLevel()>=80) then
			if(UTask_Wizard==74)or(UTask_Druid==74)or(UTask_Knight==74)then
							if(HaveEventItem(10)>=1)then
									tasks[1].show=1
							end;
			end;

			if(UTask_Wizard==72)or(UTask_Druid==72)or(UTask_Knight==72)then
							tasks[1].show=1
			end;
	end;

	SayTask(10387,tasks)
end;

function   renwu1()
	UTask_Wizard = GetTask(1);
	UTask_Knight = GetTask(3);
	UTask_Druid = GetTask(2);
	if  (GetLevel()>=80) then
			if(UTask_Wizard==74)or(UTask_Druid==74)or(UTask_Knight==74)and (HaveEventItem(10)>=1)then
					Talk(1,"no",10388)
					AddNormalItem(3,41,0,0,1,0)
					AddNormalItem(6,1,34,1,0,0)
					DelEventItem(10)
					Msg2Player(" Nguyªn Thñy Thiªn T«n ®· gióp b¹n kh«i phôc Khø Lai phï. NhËn ®­îc viªn Lam b¶o th¹ch.")
					if  (GetPlayerType()==2)  then
							SetTask(2,80)
							TaskNote(29,30)
					end;
					if  (GetPlayerType()==1)  then
							SetTask(1,80)
							TaskNote(28,35)
					end;
					if  (GetPlayerType()==0)  then
							SetTask(3,80)
							TaskNote(27,31)
					end;
		
			end;

			if(UTask_Wizard==72)or(UTask_Druid==72)or(UTask_Knight==72)then
					MsgBox(10389,"yes","no")
			end;
	end;
end;

function   yes()
			Talk(1,"no",10390)
			if  (GetPlayerType()==2)  then
					Msg2Player("T×m Tróc gi¶n")
					SetTask(2,73)
					TaskNote(29,28)
			elseif  (GetPlayerType()==1)  then
					Msg2Player("T×m Tróc gi¶n")
					SetTask(1,73)
					TaskNote(28,33)
			elseif  (GetPlayerType()==0)  then
					Msg2Player("T×m Tróc gi¶n")
					SetTask(3,73)
					TaskNote(27,29)
			end;
end;

function   no()
		CloseDialog()
end;

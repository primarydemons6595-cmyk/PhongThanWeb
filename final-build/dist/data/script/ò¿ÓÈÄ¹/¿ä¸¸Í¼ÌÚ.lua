--description: ¿ä¸¸Í¼ÌÚ
--author: yichaun
--date: 2004/6/29

function main(sel)
	tasks = 
	{
		{"Khai Trİ","renwu1";show=0}
	}
	UTask_20 = GetTask(30);
	if (UTask_20==1)  or  (UTask_20==3)or(UTask_20==9)or(UTask_20==11) then
			tasks[1].show=1
	end;
	SayTask(10160,tasks)
end;

function   renwu1()
	UTask_20 = GetTask(30);
	if(UTask_20==1)then
		Talk(1,"no",10161)
		Msg2Player("NhËn ®­îc sù chØ dÉn cña Khoa Phô.")
		TaskNote(13,3)
		SetTask(30,UTask_20+4)
	end;
	if(UTask_20==3)then
		Talk(1,"no",10161)
		Msg2Player("NhËn ®­îc sù chØ dÉn cña Khoa Phô.")
		TaskNote(13,5)
		SetTask(30,UTask_20+4)
	end;
	if(UTask_20==9)then
		Talk(1,"no",10161)
		Msg2Player("NhËn ®­îc sù chØ dÉn cña Khoa Phô.")
		TaskNote(13,4)
		SetTask(30,UTask_20+4)
	end;
	if(UTask_20==11) then
		Talk(1,"no",10161)
		Msg2Player("NhËn ®­îc sù chØ dÉn cña Khoa Phô.")
		TaskNote(13,7)
		SetTask(30,UTask_20+4)
	end;
end;

function no()
		CloseDialog()
end;

--description: ∂‡±¶µ¿»À
--author: yichuan
--date: 2004/6/10

function main()
		local tasks =
		{
			   {"Ma huy’t","renwu1";show=0}
		}
		UTask_Druid=GetTask(2);
		if(UTask_Druid==32)and(HaveEventItem(18)==1)  then
				tasks[1].show=1
		end;
		SayTask(10001,tasks)
end;

function  renwu1()
			Talk(2,"yes",10002,10003)
		
end;

function  yes()
		Talk(1,"no",10004)
		SetTask(2,33)
		DelEventItem(18)
		AddEventItem(19)
		TaskNote(29,12)
		Msg2Player("Mang Kim Hµ qu∏n v“ B›ch Du cung, nhÀn Æ≠Óc Ma Huy’t.")
end;

function   no()
		CloseDialog()
end;

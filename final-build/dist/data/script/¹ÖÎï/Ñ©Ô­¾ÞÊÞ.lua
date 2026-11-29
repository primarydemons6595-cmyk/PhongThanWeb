--description: ÌìÎâ¾ŞÊŞ
--author: yichuan
--date: 2004/6/27

function OnDeath()
	UTask_05 = GetTask(15);
	if (UTask_05 == 5)  then
		SetTask(15,6)
		Msg2Player("§· diÖt ®­îc YÓm Háa, quay vÒ phôc mÖnh V©n Trung Tö.")
		TaskNote(5,3)
	end;
end;

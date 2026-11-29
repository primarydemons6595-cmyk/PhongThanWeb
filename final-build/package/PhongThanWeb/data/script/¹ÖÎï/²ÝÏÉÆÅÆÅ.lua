--description: ·ÉÊó¾«-ÈÎÎñ¹ÖÎï
--author: yichuan
--date: 2004/6/29

function OnDeath()
	UTask_25 = GetTask(35);
		if (UTask_25==3)  and  (GetPlayerType()==2) and (HaveEventItem(28)<=2) then
				Msg2Player("NhËn ®­îc 1 m¶nh ThÇn Khİ.")
				TaskNote(17,3)
				AddEventItem(28)
				SetTask(35,4)
		end;
		if (UTask_25==4)  and  (GetPlayerType()==2) and (HaveEventItem(28)<=2) then
				Msg2Player("NhËn ®­îc 1 m¶nh ThÇn Khİ.")
				TaskNote(17,4)
				AddEventItem(28)
				SetTask(35,5)
		end;
		if (UTask_25==5)  and  (GetPlayerType()==2) and (HaveEventItem(28)<=2) then
				Msg2Player("NhËn ®­îc 1 m¶nh ThÇn Khİ.")
				TaskNote(17,5)
				AddEventItem(28)
				SetTask(35,6)
		end;
end;

--description: »·¹·½«¾ü
--author: yichuan
--date: 2004/6/29

function OnDeath()
		UTask_15=GetTask(25);
		       j=random(1,6)
		if(UTask_15==1) and (GetPlayerType()==0)and(j==1)then
					AddEventItem(21)
					Msg2Player("NhËn ®­îc l­ìi ®ao.")
		end;
		if(UTask_15==1) and (GetPlayerType()==0)and(j==2)then
					AddEventItem(22)
					Msg2Player("NhËn ®­îc th©n ®ao.")
		end;
		if(UTask_15==1) and (GetPlayerType()==0)and(j==3)then
					AddEventItem(23)
					Msg2Player("NhËn ®­îc c¸n ®ao.")
		end;
end;

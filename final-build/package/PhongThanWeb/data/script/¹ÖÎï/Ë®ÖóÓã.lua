--description: Ë®ÖóÓã-Ã÷Öé°µÍ¶ÈÎÎñ
--author: chensong
--date: 2004/7/13

function OnDeath(sel)
	UTask_cg_1 = GetTask(41);
	i=random(1,3); 
	if (i>=3) then
		if (UTask_cg_1==20)then
			AddEventItem(34)
			Msg2Player("Thu ®­îc Chóc Ng­ huyÕt.")
			TaskNote(20,7)
			SetTask(41,UTask_cg_1+1)
		end;
		if(UTask_cg_1==22)then
			AddEventItem(34)
			Msg2Player("Thu ®­îc Chóc Ng­ huyÕt.")
			TaskNote(20,10)
			SetTask(41,UTask_cg_1+1)
		end;
		if(UTask_cg_1==24)then
			AddEventItem(34)
			Msg2Player("Thu ®­îc Chóc Ng­ huyÕt.")
			TaskNote(20,9)
			SetTask(41,UTask_cg_1+1)
		end;
		if(UTask_cg_1==26)then
			AddEventItem(34)
			Msg2Player("Thu ®­îc Chóc Ng­ huyÕt.")
			TaskNote(20,11)
			SetTask(41,UTask_cg_1+1)
		end;
	end;
end;
	

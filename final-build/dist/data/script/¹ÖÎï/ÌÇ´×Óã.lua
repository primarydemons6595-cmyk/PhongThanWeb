--description: ÌÇ´×Óã-Ã÷Öé°µÍ¶ÈÎÎñ
--author: chensong
--date: 2004/7/13

function OnDeath(sel)
	UTask_cg_1 = GetTask(41);
	i=random(1,3); 
	if  (i>=3) then
		if(UTask_cg_1==20)then
			AddEventItem(35)
			Msg2Player("Thu ®­îc Thè Ng­ huyÕt.")
			TaskNote(20,5)
			SetTask(41,UTask_cg_1+4)
		end;
		if(UTask_cg_1==21)then
			AddEventItem(35)
			Msg2Player("Thu ®­îc Thè Ng­ huyÕt.")
			TaskNote(20,9)
			SetTask(41,UTask_cg_1+4)
		end;
		if(UTask_cg_1==22)then
			AddEventItem(35)
			Msg2Player("Thu ®­îc Thè Ng­ huyÕt.")
			TaskNote(20,8)
			SetTask(41,UTask_cg_1+4)
		end;
		if(UTask_cg_1==23)then
			AddEventItem(35)
			Msg2Player("Thu ®­îc Thè Ng­ huyÕt.")
			TaskNote(20,11)
			SetTask(41,UTask_cg_1+4)
		end;
	end;
end;

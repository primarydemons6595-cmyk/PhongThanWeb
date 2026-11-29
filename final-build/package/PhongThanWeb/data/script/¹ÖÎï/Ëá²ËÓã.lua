--description: À·≤À”„-√˜÷È∞µÕ∂»ŒŒÒ
--author: chensong
--date: 2004/7/13

function OnDeath(sel)
	UTask_cg_1 = GetTask(41);
	i=random(1,3); 
	if (i>=3)  then
		if(UTask_cg_1==20)then
			AddEventItem(36)
			Msg2Player("Thu Æ≠Óc Th” Huy’t ng≠.")
			TaskNote(20,6)
			SetTask(41,UTask_cg_1+2)
		end;
		if(UTask_cg_1==21)then
			AddEventItem(36)
			Msg2Player("Thu Æ≠Óc Th” Huy’t ng≠.")
			TaskNote(20,10)
			SetTask(41,UTask_cg_1+2)
		end;
		if(UTask_cg_1==24)then
			AddEventItem(36)
			Msg2Player("Thu Æ≠Óc Th” Huy’t ng≠.")
			TaskNote(20,8)
			SetTask(41,UTask_cg_1+2)
		end;
		if(UTask_cg_1==25)then
			AddEventItem(36)
			Msg2Player("Thu Æ≠Óc Th” Huy’t ng≠.")
			TaskNote(20,11)
			SetTask(41,UTask_cg_1+2)
		end;
	end;
end;
	

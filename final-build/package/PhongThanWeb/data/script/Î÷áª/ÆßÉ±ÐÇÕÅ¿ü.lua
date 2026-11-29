--description: ¹ó×å¡ª¡ªÎ÷áªÉ±ÑıÈÎÎñ
--author:chensong
--date: 2004/7/14

function OnDeath()
    UTask_xq_2 = GetTask(52);
	MyIndex=PlayerIndex;
	if (GetTeamSize()==3) then
		for i=-1,15 do 
			n=GetTeamMember(i)
			PlayerIndex=n
			if (GetTask(52)>=16) and (GetTask(52)<=18) then
				PlayerIndex=MyIndex
				SetTask(52,UTask_xq_2+1)
			end;
		end;
		if (GetTask(52)==19) then
			for i=-1,15 do 
				n=GetTeamMember(i)
				PlayerIndex=n
				Msg2Player("H¹ s¸t Tr­¬ng Khuª.")
				AddNote("H¹ s¸t Tr­¬ng Khuª.")
				SetTask(52,20)
			end;
		end;
	end;
end;

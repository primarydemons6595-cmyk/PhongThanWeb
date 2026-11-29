--description: ’¯¬\-“Ï?÷˜œﬂ?ŒÒ
--author: yichuan
--date:2004/8/2

function OnDeath()
	w,x,y=GetWorldPos()
	if(GetTeam()~=0)then
		-- £V∞v«Í(ì£°ºìª£Vïsí˘í√¸RíÀ˙Y)
		local oldPlayer=PlayerIndex
		local membercount=GetTeamSize()
		-- ¶¿µﬂ∞v∆Í∞v¸z
		for i=1,membercount do
			PlayerIndex=GetTeamMember(i)
			calc_task(w)
		end
		PlayerIndex=oldPlayer
	else
		-- ΩW∞v«Í
		calc_task(w)
	end;
end;

function calc_task(w1)
	w,x,y=GetWorldPos()
	if(w==w1)then
		UTask_Druid = GetTask(2);
		UTask_Wizard = GetTask(1);
		UTask_Knight = GetTask(3);
		if  (GetPlayerType()==2)  and  (GetLevel()>=55)  and  (UTask_Druid == 51) then
				AddEventItem(4)
				Msg2Player("Di÷t Æ≠Óc Trπnh Nanh th«n thÛ, Æoπt Æ≠Óc Th«n DÙ k›nh.")
				SetTask(2,52)
				TaskNote(29,20)
		elseif  (GetPlayerType()==1)  and  (GetLevel()>=55)  and  (UTask_Wizard == 51)  then
				AddEventItem(4)
				Msg2Player("Di÷t Æ≠Óc Trπnh Nanh th«n thÛ, Æoπt Æ≠Óc Th«n DÙ k›nh.")
				SetTask(1,52)
				TaskNote(28,25)
		elseif  (GetPlayerType()==0)  and  (GetLevel()>=55)  and  (UTask_Knight == 51) then
				AddEventItem(4)
				Msg2Player("Di÷t Æ≠Óc Trπnh Nanh th«n thÛ, Æoπt Æ≠Óc Th«n DÙ k›nh.")
				SetTask(3,52)
				TaskNote(27,21)
		end;
	end
end;

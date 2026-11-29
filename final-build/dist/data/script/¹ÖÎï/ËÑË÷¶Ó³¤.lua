--description: ËÑË÷¶Ï³¤
--author: yichuan
--date:2004/8/2

function OnDeath()
	w,x,y=GetWorldPos()
	if(GetTeam()~=0)then
		-- ¦³¶¤¥î(¥]¬A¥u¦³¦Û¤v¤@­Ó¤Hªº)
		local oldPlayer=PlayerIndex
		local membercount=GetTeamSize()
		-- ¹M¾ú¶¤¤¤¶¤­û
		for i=1,membercount do
			PlayerIndex=GetTeamMember(i)
			calc_task(w)
		end
		PlayerIndex=oldPlayer
	else
		-- µL¶¤¥î
		calc_task(w)
	end;
end

function calc_task(w1)
	w,x,y=GetWorldPos()
	if(w==w1)then
		UTask_Druid = GetTask(2);
		UTask_Wizard = GetTask(1);
		UTask_Knight = GetTask(3);
		if  (GetPlayerType()==2)  and  (GetLevel()>=75)  and  (UTask_Druid == 73) then
				AddEventItem(10)
				Msg2Player("NhËn ®­îc Tróc Gi¶n, quay vÒ gÆp Nguyªn Thñy Thiªn T«n.")
				SetTask(2,74)
				TaskNote(29,29)
		elseif  (GetPlayerType()==1)  and  (GetLevel()>=75)  and  (UTask_Wizard == 73)  then
				AddEventItem(10)
				Msg2Player("NhËn ®­îc Tróc Gi¶n, quay vÒ gÆp Nguyªn Thñy Thiªn T«n.")
				SetTask(1,74)
				TaskNote(28,34)
		elseif  (GetPlayerType()==0)  and  (GetLevel()>=75)  and  (UTask_Knight == 73) then
				AddEventItem(10)
				Msg2Player("NhËn ®­îc Tróc Gi¶n, quay vÒ gÆp Nguyªn Thñy Thiªn T«n.")
				SetTask(3,74)
				TaskNote(27,30)
		end;
	end
end;

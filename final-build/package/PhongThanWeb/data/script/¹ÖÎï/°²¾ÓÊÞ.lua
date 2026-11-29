--description: ¾ÞÊÞ-?Îñ¹ÖÎï
--author: yichuan
--date: 2004/6/29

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
end;

function calc_task(w1)
	w,x,y=GetWorldPos()
	if(w==w1)then
		UTask_Knight = GetTask(3);
		UTask_Wizard = GetTask(1);
		UTask_Druid = GetTask(2);
		if(UTask_Knight ==42) or  (UTask_Wizard ==42)  or  (UTask_Druid ==42 )then
			Msg2Player("DiÖt trõ Cù D· t×m ®­îc 1 tÊm An C­ ®å.")
			AddEventItem(3)
			if(GetPlayerType()==0)then
					SetTask(3,43)
					TaskNote(27,18)
			end;
			if(GetPlayerType()==1)then
					SetTask(1,43)
					TaskNote(28,22)
			end;
			if(GetPlayerType()==2)then
					SetTask(2,43)
					TaskNote(29,17)
			end;
		end;
	end
end
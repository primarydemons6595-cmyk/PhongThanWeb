--description: ±â?Ç°ÊÀ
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
			local UTask_num = GetTask(42);--42ºÅ±äÁ¿ÓÃÀ´¼ÇÂ¼65¼¶Ö÷Ïß?ÎñÏÂ£¬ÊÇ·ñ´òÍê3¸ö?Îñ¹Ö
			i=random(1,10)
			if (UTask_num==0)or(UTask_num==1)or (UTask_num==2)or (UTask_num==3)then
				if  (GetPlayerType()==2)  and  (GetLevel()>=65)  and  (UTask_Druid == 63)  and(i<=5)then
						AddEventItem(7)
						Msg2Player("T×m ®­îc mét quyÓn Y phæ kú bİ Huúnh §Õ Néi Kinh.")
						SetTask(42,UTask_num+4)
				elseif  (GetPlayerType()==1)  and  (GetLevel()>=65)  and  (UTask_Wizard ==63)  and(i<=2)then
						AddEventItem(7)
						Msg2Player("T×m ®­îc mét quyÓn Y phæ kú bİ Huúnh §Õ Néi Kinh.")
						SetTask(42,UTask_num+4)
				elseif  (GetPlayerType()==0)  and  (GetLevel()>=65)  and  (UTask_Knight == 63) and(i<=2)then
						AddEventItem(7)
						Msg2Player("T×m ®­îc mét quyÓn Y phæ kú bİ Huúnh §Õ Néi Kinh.")
						SetTask(42,UTask_num+4)
				end;
			
			end;
		end 
end;

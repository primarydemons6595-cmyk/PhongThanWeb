--description: 干将前世
--author: yichuan
--date:2004/8/2

function OnDeath()
	w,x,y=GetWorldPos()
	if(GetTeam()~=0)then
		-- Τ钉ヮ(珹Τ)
		local oldPlayer=PlayerIndex
		local membercount=GetTeamSize()
		-- 筂菌钉い钉
		for i=1,membercount do
			PlayerIndex=GetTeamMember(i)
			calc_task(w)
		end
		PlayerIndex=oldPlayer
	else
		-- 礚钉ヮ
		calc_task(w)
	end;
end;

function calc_task(w1)
	w,x,y=GetWorldPos()
	if(w==w1)then
		UTask_Druid = GetTask(2);
		UTask_Wizard = GetTask(1);
		UTask_Knight = GetTask(3);
		local UTask_num = GetTask(42);--42号变量用来记录65级主线?务下，是否打完3个?务怪
		i=random(1,10)
		if (UTask_num==0)or(UTask_num==2)or (UTask_num==4)or (UTask_num==6)then
			if  (GetPlayerType()==2)  and  (GetLevel()>=65)  and  (UTask_Druid == 63)  and  (i<=2)then
					AddEventItem(8)
					Msg2Player("L蕐 頲 Luy謓 Kim thu藅.")
					SetTask(42,UTask_num+1)
			elseif  (GetPlayerType()==1)  and  (GetLevel()>=65)  and  (UTask_Wizard == 63) and(i<=2)then
					AddEventItem(8)
					Msg2Player("L蕐 頲 Luy謓 Kim thu藅.")
					SetTask(42,UTask_num+1)
			elseif  (GetPlayerType()==0)  and  (GetLevel()>=65)  and  (UTask_Knight == 63) and(i<=5)then
					AddEventItem(8)
					Msg2Player("L蕐 頲 Luy謓 Kim thu藅.")
					SetTask(42,UTask_num+1)
			end;
		
		end;
	end
end;

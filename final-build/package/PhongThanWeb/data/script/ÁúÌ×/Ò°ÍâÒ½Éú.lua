--description: Ò©µê-Ò©¢»ºØÊÛÉÌ
--author: yichuan
--date: 2004/6/10

function main(sel)
	tasks = 
	{
		{"TrÞ th­¬ng","yes_1";show=1},
		{"Mua b¸n","yes_2";show=1},
		{"S­ ®å luyÖn thøc","shitu_tu";show=0},
		{"Hiªn Viªn ThÝ luyÖn ","shitu_huo";show=0},
	}
	local mapid,x,y=GetWorldPos()
	if(GetTask(899)==2)and(mapid==23)then
		tasks[3].show=1;
	end
	if(GetTask(899)==5)and(mapid==26)then
		tasks[3].show=1;
	end
	if(GetTask(901)==3)and(mapid==29)then
		tasks[4].show=1;
	end
	if(GetTask(901)==4)and(mapid==30)then
		tasks[4].show=1;
	end
	if(GetTask(304)==10)and(mapid==10)then
			Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ thÕ, mau quay vÒ thao tr­êng b¸o cho vâ s­ ®i.")
			SetTask(304,100)
			TaskNote(31,0)
	elseif(GetTask(304)==23)and(mapid==23)then
			Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ thÕ, mau quay vÒ thao tr­êng b¸o cho vâ s­ ®i.")
			SetTask(304,100)
			TaskNote(31,0)
	elseif(GetTask(304)==26)and(mapid==26)then
			Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ thÕ, mau quay vÒ thao tr­êng b¸o cho vâ s­ ®i.")
			SetTask(304,100)
			TaskNote(31,0)
	elseif(GetTask(304)==29)and(mapid==29)then
			Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ thÕ, mau quay vÒ thao tr­êng b¸o cho vâ s­ ®i.")
			SetTask(304,100)
			TaskNote(31,0)
	elseif(GetTask(304)==30)and(mapid==30)then
			Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ thÕ, mau quay vÒ thao tr­êng b¸o cho vâ s­ ®i.")
			SetTask(304,100)
			TaskNote(31,0)
	elseif(GetTask(314)==10)and(mapid==10)then
			Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ vÇy: !@#$%^. Mau vÒ b¸o tin cho Hoµng Thiªn Hãa.")
			SetTask(314,100)
	elseif(GetTask(314)==23)and(mapid==23)then
			Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ vÇy: !@#$%^. Mau vÒ b¸o tin cho Hoµng Thiªn Hãa.")
			SetTask(314,100)
	elseif(GetTask(314)==26)and(mapid==26)then
			Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ vÇy: !@#$%^. Mau vÒ b¸o tin cho Hoµng Thiªn Hãa.")
			SetTask(314,100)
	elseif(GetTask(314)==29)and(mapid==29)then
			Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ vÇy: !@#$%^. Mau vÒ b¸o tin cho Hoµng Thiªn Hãa.")
			SetTask(314,100)
	elseif(GetTask(314)==30)and(mapid==30)then
			Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ vÇy: !@#$%^. Mau vÒ b¸o tin cho Hoµng Thiªn Hãa.")
			SetTask(314,100)
	elseif(mapid==23)or(mapid==26)or(mapid==29)or(mapid==30)then
			SayTask(10186,tasks)
	else
			MsgBox(10322,"yes","no")
	end;

end;

function judge_relation()		--º¡¨¬®v®{2¤H¶¤
	local mark=0
	if(GetTeam()~=0)then			-- ¦³¶¤¥î	
		if(GetTeamSize()==2)then	--2¤H¶¤
			if(IsCaptain()==0)then
				n=GetTeamMember(1)
			else
				n=GetTeamMember(2)
			end;
			mark=IsMasterPRRelation(n)
		end
	end
	return mark
end

function shitu_tu()
	local mark=judge_relation()
	if(mark==1)then
		if(HaveIBBuff(216)~=0)then
			RestoreLife()
			RestoreMana()
			if(GetTask(899)==2)then
				SetTask(899,3)
				TaskNote(43,1)
				MsgBox("Chµo mõng ®Õn <color=green>Sa m¹c Thæ Thµnh<color>. Ng­¬i ®· hoµn thµnh <color=green>b­íc 2<color> cña nhiÖm vô, ta sÏ gióp ng­¬i håi phôc tinh lùc! Cè g¾ng lªn!","no")
			elseif(GetTask(899)==5)then
				SetTask(899,6)
				TaskNote(43,4)
				MsgBox("Chµo mõng ®Õn <color=green>Sa m¹c chÕt<color>. Ng­¬i ®· hoµn thµnh nhiÖm vô. Mau vÒ phôc mÖnh Thæ Hµnh T«n!","no")
			end
		else
			MsgBox("Xin lçi! NhiÖm vô ®· thÊt b¹i. Xin h·y tiÕn hµnh l¹i tõ ®Çu.","no")
		end
	else
		MsgBox("Xin h·y duy tr× tr¹ng th¸i tæ ®éi, ta sÏ gióp ng­¬i phôc håi thÓ lùc!","no")
	end
end

function shitu_huo()
	local mark=judge_relation()
	if(mark==1)then
		if(HaveIBBuff(216)~=0)then
			RestoreLife()
			RestoreMana()
			if(GetTask(901)==3)then
				SetTask(901,4)
				TaskNote(45,2)
				MsgBox("Chµo mõng ®Õn <color=green>TÇng 3 Hiªn Viªn ®éng<color>. Ng­¬i ®· hoµn thµnh <color=green>b­íc 3<color> cña nhiÖm vô, ta sÏ gióp ng­¬i håi phôc tinh lùc! Cè g¾ng lªn!","no")
			elseif(GetTask(901)==4)then
				SetTask(901,5)
				TaskNote(45,3)
				MsgBox("Chµo mõng ®Õn <color=green>TÇng 4 Hiªn Viªn ®éng<color>. Ng­¬i ®· hoµn thµnh <color=green>b­íc 4<color>, ta sÏ gióp ng­¬i håi phôc tinh lùc! Cè g¾ng lªn!","no")
			end		else
			MsgBox("Xin lçi! NhiÖm vô ®· thÊt b¹i. Xin h·y tiÕn hµnh l¹i tõ ®Çu.","no")
		end
	else
		MsgBox("Xin h·y duy tr× tr¹ng th¸i tæ ®éi, ta sÏ gióp ng­¬i phôc håi thÓ lùc!","no")
	end
end

function yes_1()
	local t=SystemTime()-GetTask(763)
	if (t>=1800)then
		yes_3()
	else
		Talk(1,"no","Mçi lÇn trÞ th­¬ng cho mét ng­êi hao tæn cña ta mét l­îng nguyªn khÝ nhÊt ®Þnh, mÊt n÷a giê míi håi phôc. Ng­¬i h·y quay l¹i sau nhÐ!")
	end;
end;

function yes_3()
	RestoreLife()
	RestoreMana()
	SetTask(763,SystemTime())
	Msg2Player("Sinh lùc vµ néi lùc cña b¹n ®· hoµn toµn håi phôc.")
	CloseDialog()
end;

function yes_2()
	CloseDialog()
	Sale(23);
end;

function yes()
		CloseDialog()
		Sale(15);
end;

function no()
		CloseDialog()
end;

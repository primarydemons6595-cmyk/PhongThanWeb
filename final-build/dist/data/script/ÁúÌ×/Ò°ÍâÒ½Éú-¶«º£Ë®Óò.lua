--description: ÃÄ©±-ÃÄ¡¼¶P°â°Ó
--author: yichuan
--date: 2004/6/10


function main(sel)
	tasks = 
			{
				{"§«ng H¶i ThÝ LuyÖn","shitu";show=0}
			}
	if(GetTask(900)==1)then
		tasks[1].show=1;
		SayTask("Th¸m hiÓm mª cung sÏ gióp n©ng cao n¨ng lùc, ta sÏ gióp ng­¬i trong suèt hµnh tr×nh. ",tasks)
	else
		if(GetTask(304)==37)then
				Talk(1,"no","T×nh h×nh ë ®©y ®¹i kh¸i nh­ thÕ, mau quay vÒ thao tr­êng b¸o cho vâ s­ ®i.")
				SetTask(304,100)
				TaskNote(31,0)
		elseif(GetTask(314)==37)then
				Talk(1,"no","ë ®©y cã con ¤ Quy nghe nãi tinh th«ng binh ph¸p, mau vÒ b¸o tin cho Hoµng Thiªn Hãa.")
				SetTask(314,100)
		else
				MsgBox(10322,"yes","no")
		end;
	end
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

function shitu()
	local mark=judge_relation()
	if(mark==1)then
		if(HaveIBBuff(216)~=0)then
			RestoreLife()
			RestoreMana()
			SetTask(900,2)
			TaskNote(44,0)
			MsgBox("Chµo mõng ®Õn<color=green>§«ng H¶i Thñy Vùc<color>. Ng­¬i ®· hoµn thµnh <color=green>b­íc 1<color> cña nhiÖm vô, ta sÏ gióp ng­¬i håi phôc tinh lùc! Cè g¾ng lªn!","no")
		else
			MsgBox("Xin lçi! NhiÖm vô ®· thÊt b¹i. Xin h·y tiÕn hµnh l¹i tõ ®Çu.","no")
		end
	else
		MsgBox("Xin h·y duy tr× tr¹ng th¸i tæ ®éi, ta sÏ gióp ng­¬i phôc håi thÓ lùc!","no")
	end
end

function yes()
		CloseDialog()
		Sale(15);
end;

function no()
		CloseDialog()
end;
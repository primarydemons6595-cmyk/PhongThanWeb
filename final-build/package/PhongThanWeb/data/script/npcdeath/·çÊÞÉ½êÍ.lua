--∑Á ﬁ…ΩÍÕµƒÀ¿ÕˆΩ≈±æ

CREATURE_NAME="Thi’t CËt"

function OnDeath(npcidx)
	-- ¿∂π÷¥¶¿Ì
	local npcchr=GetHardNpcAttrib(npcindex)
	if(npcchr>=0)then
		--¿∂π÷
		--∞Àÿ‘œµÕ≥¥¶¿Ì
		local i=GetLevel()-GetNpcLevel(npcindex)
		if(i<=10)then
			if(npcchr==0)then
				ThrowItem(npcindex, PlayerIndex,3,15,0,1,0,0)
			elseif(npcchr==1)then	
				ThrowItem(npcindex, PlayerIndex,3,17,0,1,0,0)
			elseif(npcchr==2)then	
				ThrowItem(npcindex, PlayerIndex,3,16,0,1,0,0)
			elseif(npcchr==3)then	
				ThrowItem(npcindex, PlayerIndex,3,21,0,1,0,0)
			elseif(npcchr==4)then	
				ThrowItem(npcindex, PlayerIndex,3,18,0,1,0,0)
			elseif(npcchr==5)then	
				ThrowItem(npcindex, PlayerIndex,3,20,0,1,0,0)
			elseif(npcchr==6)then	
				ThrowItem(npcindex, PlayerIndex,3,19,0,1,0,0)
			elseif(npcchr==7)then	
				ThrowItem(npcindex, PlayerIndex,3,19,0,1,0,0)
			end;
		end;
	else
		--∆’Õ®π÷
		do_ylongtask()
	end;
end;

--∂´“ƒ»ŒŒÒ--Ÿ»¡˙»ŒŒÒ
function do_ylongtask()
	if(GetTask(589)>=2)and(GetTask(589)<=21)and(GetTask(589)~=30)then
		local count=21-GetTask(589);
		if(count > 0)then
			Msg2Player("Bπn cﬂn ph∂i hπ "..count.."Thi’t CËt.")
			SetTask(589,GetTask(589)+1)
		else
			Msg2Player("Bπn Æ∑ hoµn thµnh nhi÷m vÙ cÒa Y”n Long")
			TaskNote(39,1)
			SetTask(589,30)
		end;
	end;
end;

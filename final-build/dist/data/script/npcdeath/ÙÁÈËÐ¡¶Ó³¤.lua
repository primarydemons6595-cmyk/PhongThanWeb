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
	end;

	if(GetTask(576)==1)and(GetBit(GetTask(580),3)==1)then
		h,m,s = GetHMS()
		if((h>=19)and(h<21))then
			local count=GetTask(577)-1
			SetTask(577,count)
			if(count==0)then
				SetTask(576,2)
				Msg2Player("Bπn Æ∑ hoµn thµnh nhi÷m vÙ, mau Æ’n g∆p L˝ Tﬁnh Æ” phÙc m÷nh!")
			else
				Msg2Player("Bπn cﬂn ph∂i ti™u di÷t "..count.."∂i Nh©n")
			end
		else
			Msg2Player("ThÍi gian hoπt ÆÈng Æ∑ qua, ngµy mai h∑y quay lπi nh–!")
			SetTask(576,0)
		end
	end

end;

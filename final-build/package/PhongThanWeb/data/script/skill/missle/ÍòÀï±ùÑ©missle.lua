-- yangyankun£»2009-12-16£»ÍòÀï±ùÑ©¼¼ÄÜ×Óµ¯ÃüÖÐ½Å±¾£»
gIceBuff = {1200, 1201, 1202, 1203, 1204, 1205, 1206, 1207, 1208, 1209}
gSkillBuff = {
		[1] = 1211,	-- ±ù·â
		[2] = 1210,	-- º®±ù´Ì¹Ç
	     }

gBaseHurt = 60 -- »ù´¡ÉËº¦
gAdditHurt = 60 -- ¸½¼ÓÉËº¦

function OnHitTarget(npcidx)
	if( IsPlayer(npcidx) == 1 ) then
		local oldPlayer = PlayerIndex
		PlayerIndex = NpcIdx2PIdx(npcidx)
			local buffIndex = 0
			for i=1,table.getn(gIceBuff) do
				if (HaveIBBuff(gIceBuff[i]) > 0) then
					buffIndex = i
					break
				end
			end

			if (GetIBBuffCount()>=32) then

			else
				AddIBBuff(gSkillBuff[1])
			end


			local plyNpcIdx = PlayerIndexToNpcIndex(PlayerIndex)
			local beforeLife = GetNpcLife(plyNpcIdx)
			local plyColdResist = GetNpcColdResist(plyNpcIdx)
			local hurtValue = (gBaseHurt + (buffIndex*gAdditHurt))*((100-plyColdResist)/100)
			local afterLife = 0
			if (beforeLife >= hurtValue) then
				afterLife = beforeLife - hurtValue
			else
				afterLife = 1
			end

			SetNpcLife(plyNpcIdx, afterLife)
		PlayerIndex = oldPlayer
	end
end
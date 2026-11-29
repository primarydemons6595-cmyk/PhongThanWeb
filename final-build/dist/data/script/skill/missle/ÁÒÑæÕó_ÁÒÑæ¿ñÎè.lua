-- yangyankun；2009-12-16；烈焰狂舞技能子弹命中脚本；

DeBuffID = {

		[1] = 1259,
		[2] = 1260,
		[3] = 1261,
	}

nBaseHurt	= 60 -- 基础伤害

nAdditHurt	= 60 -- 附加伤害

function OnHitTarget(npcidx)
	if( IsPlayer(npcidx) == 1 ) then

		local selfBuff, buff1, buff2 = Get_BuffType()

		if(selfBuff ~= -1)then

			local oldPlayer = PlayerIndex

			PlayerIndex = NpcIdx2PIdx(npcidx)

			if HaveIBBuff(buff1) > 0 or HaveIBBuff(buff2) > 0  then

				local plyNpcIdx = PlayerIndexToNpcIndex(PlayerIndex)

				local beforeLife = GetNpcLife(plyNpcIdx)

				local plyFireValue = GetFireR(0)

				local hurtValue = (nBaseHurt + (selfBuff*nAdditHurt))*((100 - plyFireValue)/100)

				local afterLife = 0

				if (beforeLife >= hurtValue) then

					afterLife = beforeLife - hurtValue

				else

					afterLife = 1

				end

				SetNpcLife(plyNpcIdx, afterLife)

			end

			PlayerIndex = oldPlayer
		end
	end
end

function Get_BuffType()	--返回值说明：1自己的BuffID 2、另外一种BuffID 3、第三种BuffID

	if HaveIBBuff(DeBuffID[1]) > 0 then

		return DeBuffID[1], DeBuffID[2], DeBuffID[3]

	elseif HaveIBBuff(DeBuffID[2]) > 0 then

		return DeBuffID[2], DeBuffID[1], DeBuffID[3]

	elseif HaveIBBuff(DeBuffID[3]) > 0 then

		return DeBuffID[3], DeBuffID[1], DeBuffID[2]

	else

		return -1, -1, -1

	end

end

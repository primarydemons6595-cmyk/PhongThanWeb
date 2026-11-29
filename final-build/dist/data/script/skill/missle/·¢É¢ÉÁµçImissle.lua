--description: 闪电子弹命中脚本
--author: yangtao
--date: 2009/12/28

BASE_DAMAGE = 500
function OnHitTarget(npcidx)
	if( IsPlayer(npcidx) == 1 ) then
		local oldPlayer = PlayerIndex
		PlayerIndex = NpcIdx2PIdx(npcidx)

		-- 玩家释放技能
		PlayerCastSkill(1, 759, 1)

		-- 给玩家加伤害
		local plyNpcIdx = PlayerIndexToNpcIndex(PlayerIndex)
		local beforeLife = GetNpcLife(plyNpcIdx)
		local plyLightResist = GetNpcLightResist(plyNpcIdx)

		local hurtValue = BASE_DAMAGE * ((100 - plyLightResist)/100)
		local afterLife = 0
		if (beforeLife >= hurtValue) then
			afterLife = beforeLife - hurtValue
		else
			afterLife = 1
		end
		SetNpcLife(plyNpcIdx, afterLife)

		-- 添加瘫软BUFF
		if(HaveIBBuff(1216) > 0) then
			RemoveIBBuff(1216)
		end
		AddIBBuff(1216)

		PlayerIndex = oldPlayer
	end
end
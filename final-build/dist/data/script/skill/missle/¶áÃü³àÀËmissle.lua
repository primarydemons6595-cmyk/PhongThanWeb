--description: 闪电子弹命中脚本
--author: yangtao
--date: 2009/12/28

DAMAGE_PERCENT = 0.8

function OnHitTarget(npcidx)
	if(IsPlayer(npcidx) == 1) then
		local oldPlayer = PlayerIndex
		PlayerIndex = NpcIdx2PIdx(npcidx)

		-- 给玩家加伤害
		local plyNpcIdx 	= PlayerIndexToNpcIndex(PlayerIndex)
		local beforeLife 	= GetNpcLife(plyNpcIdx)
		local hurtValue 	= DAMAGE_PERCENT * GetNpcLife(npcidx)
		local afterLife 	= 1

		if (beforeLife > hurtValue) then
			afterLife = beforeLife - hurtValue
		else
			afterLife = 1
		end
		SetNpcLife(plyNpcIdx, afterLife)

		PlayerIndex = oldPlayer
	end
end
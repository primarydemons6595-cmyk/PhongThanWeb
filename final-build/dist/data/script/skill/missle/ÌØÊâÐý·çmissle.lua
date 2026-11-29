--description: ×Óµ¯ÃüÖÐ½Å±¾
--author: Zhaoqingsong
--date: 2009-10-9

function OnHitTarget(npcidx)
	if( IsPlayer(npcidx) == 1 ) then
		local oldPlayer = PlayerIndex
		PlayerIndex = NpcIdx2PIdx(npcidx)
		if (HaveIBBuff(1124) <= 0) then
			AddIBBuff(1124)
		end
		PlayerIndex = oldPlayer
	end
end
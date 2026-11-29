-- trap.lua ÏÝÚå
--author: yanghao
--date: 20250818

TrapNpcID = 2177		-- ÏÝÚå Npc ID
TrapAliveFrame = 1800	-- ÏÝÚå³ÖÐøÖ¡Êý

function main(nSkillLevel, nMpsX, nMpsY)
	AddMyTrap(TrapNpcID, nSkillLevel, TrapAliveFrame)
end

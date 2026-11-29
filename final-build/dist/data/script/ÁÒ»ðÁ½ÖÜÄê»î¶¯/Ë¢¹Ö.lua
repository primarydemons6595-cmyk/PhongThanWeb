-- Blaze game server startup script
-- Created in 2005-03-24
-- by Cooler yujin

function main()
	AddGlobalCountNews("Anh hïng kh¾p n¬i chó ý! <color=green>BOSS Hoµng Kim<color> ®· xuÊt hiÖn ë M¹nh T©n!", 20);--ÌáÊ¾½øÈëÍòÏÉÕóµÄÍæ¼Ò¼´½«¿ª·Å¡£
	SendGlobalMessage("Anh hïng kh¾p n¬i chó ý! BOSS Hoµng Kim ®· xuÊt hiÖn ë M¹nh T©n!")

	local id = SubWorldID2Idx(15)
	if(id ~= -1) then
		local npcidx=AddNpc(440,80, id, 1630*32, 3261*32)		--ÅÌ¹Å
		local npcidx=AddNpc(441,80, id, 1640*32, 3284*32)		--´óÅô	
		local npcidx=AddNpc(447,80, id, 1617*32, 3286*32)		--¶þÀÉÉñ	
		local npcidx=AddNpc(442,60, id, 1629*32, 3300*32)		--¾ÅÓ¤	
		local npcidx=AddNpc(442,60, id, 1614*32, 3305*32)		--¾ÅÓ¤	
		local npcidx=AddNpc(442,60, id, 1643*32, 3308*32)		--¾ÅÓ¤	
		local npcidx=AddNpc(442,60, id, 1655*32, 3277*32)		--¾ÅÓ¤	
		local npcidx=AddNpc(442,60, id, 1649*32, 3252*32)		--¾ÅÓ¤	
		local npcidx=AddNpc(442,60, id, 1609*32, 3251*32)		--¾ÅÓ¤	
		local npcidx=AddNpc(442,60, id, 1603*32, 3277*32)		--¾ÅÓ¤	
		local npcidx=AddNpc(442,60, id, 1626*32, 3247*32)		--¾ÅÓ¤	
		local npcidx=AddNpc(444,60, id, 1637*32, 3032*32)		--—ƒè»
		local npcidx=AddNpc(443,60, id, 1398*32, 3069*32)		--ÇîÆæ	
		local npcidx=AddNpc(445,60, id, 1412*32, 3505*32)		--÷Ò÷Ñ	
		local npcidx=AddNpc(446,60, id, 1814*32, 3492*32)		--»ìãç	
		local npcidx=AddNpc(451,40, id, 1536*32, 3059*32)		--¸«Í·´óÀÐ	
		local npcidx=AddNpc(451,40, id, 1398*32, 3308*32)		--¸«Í·´óÀÐ	
		local npcidx=AddNpc(451,40, id, 1656*32, 3478*32)		--¸«Í·´óÀÐ	
		local npcidx=AddNpc(451,40, id, 1770*32, 3051*32)		--¸«Í·´óÀÐ	
		local npcidx=AddNpc(452,40, id, 1537*32, 3050*32)		--ÖíÁýÉñ	
		local npcidx=AddNpc(452,40, id, 1405*32, 3303*32)		--ÖíÁýÉñ	
		local npcidx=AddNpc(452,40, id, 1661*32, 3463*32)		--ÖíÁýÉñ	
		local npcidx=AddNpc(452,40, id, 1774*32, 3045*32)		--ÖíÁýÉñ	
		local npcidx=AddNpc(453,40, id, 1539*32, 3062*32)		--»ðÐ°Éñ	
		local npcidx=AddNpc(453,40, id, 1397*32, 3300*32)		--»ðÐ°Éñ	
		local npcidx=AddNpc(453,40, id, 1662*32, 3476*32)		--»ðÐ°Éñ	
		local npcidx=AddNpc(453,40, id, 1774*32, 3056*32)		--»ðÐ°Éñ	
	end;
end

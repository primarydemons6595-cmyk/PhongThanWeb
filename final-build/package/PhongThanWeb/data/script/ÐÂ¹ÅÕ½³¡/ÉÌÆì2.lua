--description: ÉÌ¾üÆìÖÄ
--author: »ÆÁÁ
--date: 2005-04-25

-- ÈÎÎñ±äÁ¿
-- 422	³¡´Î
-- 423	ÕóÓª  1ÎªÉÌ£¬2ÎªÖÜ
-- 424	¸öÈË»ı·Ö
-- 425  ¶áÆì±êÖ¾

function OnDeath()
	if 2==GetTask(423) then
		SetTask(425,1);
		Msg2MSAll(5,"Dòng sÜ phe Chu "..GetName().."®· ®o¹t ®­îc cê cña phe Th­¬ng, hiÖn ®ang rót lui! ı chİ chiÕn ®Êu cña phe Th­¬ng sa sót trÇm träng!");
		PolyMorph(419,1,0,10,-1,0)
	elseif 1==GetTask(423) then 
		--ÎÚÁú£¡
	end;
end;

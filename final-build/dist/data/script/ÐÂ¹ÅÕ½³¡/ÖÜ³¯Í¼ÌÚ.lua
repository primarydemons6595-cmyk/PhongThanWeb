--description: ÖÜ¾üÍ¼ÌÚ
--author: »ÆÁÁ
--date: 4.2

-- Mission ±äÁ¿£º
-- 1	³¡´Î´úºÅ
-- 2	ÖÜ¾üµÃ·Ö
-- 3	ÉÌ¾üµÃ·Ö
-- 5	Ê¤Àû·½
-- 6	×î¸ßµÃ·Ö¸öÈËID
-- 7	ÖÜ¾üÍ¼ÌÚNPCIDX
-- 8	ÉÌ¾üÍ¼ÌÚNPCIDX

-- ÈÎÎñ±äÁ¿
-- 422	³¡´Î
-- 423	ÕóÓª
-- 424	¸öÈË»ı·Ö

function OnDeath()
	if (GetMissionV(1) == GetTask(422))and(1 == GetTask(423)) then
		SetTask(424,(GetTask(424)+5));--¸öÈË»ı·Ö+5
		SetMissionV(3,(GetMissionV(3)+1));--ÕóÓª»ı·Ö+1
		if(GetTeam()~=0)then
			-- ÓĞ¶ÓÎé(°üÀ¨Ö»ÓĞ×Ô¼ºÒ»¸öÈËµÄ)
			local oldPlayer=PlayerIndex
			local oldCamp=GetTask(423)
			local membercount=GetTeamSize()
			w,x,y=GetWorldPos()
			-- ±éÀú¶ÓÖĞ¶ÓÔ±
			for i=1,membercount do
				PlayerIndex=GetTeamMember(i)
				w1,x1,y1=GetWorldPos()
	----------------------------------------------------------------------
				if (w==w1)and(GetTask(423)==oldCamp) then
					if (GetTask(421)>3000)and(GetTask(421)<4000)and(GetTask(423)==oldCamp) then
						SetTask(421,GetTask(421)-1)
						if (3000==GetTask(421))then
							TopMessage("hoµn thµnh nhiÖm vô ph¸ háng vËt tæ.")
						end
					end
				end
	----------------------------------------------------------------------
			end
			PlayerIndex=oldPlayer
		else
			-- ÎŞ¶ÓÎé
	----------------------------------------------------------------------
				if (GetTask(421)>3000)and(GetTask(421)<4000) then
					SetTask(421,GetTask(421)-1)
					if (3000==GetTask(421))then
						TopMessage("hoµn thµnh nhiÖm vô ph¸ háng vËt tæ.")
					end
				end
	----------------------------------------------------------------------
		end;
		Msg2MSAll(5,"VËt tæ cña phe Chu ®· bŞ ph¸ hñy, Phe Th­¬ng th¾ng!")--·¢ËÍÏûÏ¢
	else	--ÎÚÁú
		--³Í·£¸öÈË£¿
		SetMissionV(3,(GetMissionV(3)+1));--ÕóÓª»ı·Ö+1£¿
	end;
	CloseDialog();
end;

function   no()
	CloseDialog();
end;

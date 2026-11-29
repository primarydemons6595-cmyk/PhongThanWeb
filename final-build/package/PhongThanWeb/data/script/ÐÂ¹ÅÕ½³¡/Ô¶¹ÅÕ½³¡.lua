--description: Ô¶¹ÅÕ½³¡
--author: »ÆÁÁ
--date: 2005/3/31


-- Mission ±äÁ¿£º
-- 1	³¡´Î´úºÅ
-- 2	ÖÜ¾üµÃ·Ö
-- 3	ÉÌ¾üµÃ·Ö
-- 5	Ê¤Àû·½
-- 6	×î¸ßµÃ·Ö¸öÈËID
-- 7	ÖÜ¾ü±¨ÃûÈËÊı
-- 8	ÉÌ¾ü±¨ÃûÈËÊı

-- Global±äÁ¿£º
-- 0£¬ÒÑ¹Ø±Õ
-- 1£¬±¨ÃûÊ±¼ä
-- 2£¬Õ½¶·ÖĞ

-- ÈÎÎñ±äÁ¿
-- 422	³¡´Î
-- 423	ÕóÓª  1ÎªÉÌ£¬2ÎªÖÜ
-- 424	¸öÈËµ±³¡»ı·Ö
-- 425  ¶áÆì±êÖ¾
-- 426  ¸öÈË×Ü»ı·Ö

function InitMission()

	SeedTime();
	StartMissionTimer(5,10,18*15*60);--15·ÖÖÓ±¨Ãû×¼±¸Ê±¼ä
end;

function RunMission()
	if (1 == GetGlobalValue(5)) then 
		StopMissionTimer(5,10);
		BattleTime();
		StartMissionTimer(5,11,18*60*60);--60·ÖÖÓÕ½¶·Ê±¼ä
	elseif (2 == GetGlobalValue(5)) then
		StopMissionTimer(5,11);
		BonusTime();
		StartMissionTimer(5,12,18*30);--30Ãë½±ÀøÊ±¼ä
	end;
end;

function EndMission()
	StopMissionTimer(5,12);
	CoolingTime();
end;

function OnLeave(RoleIndex)
	local str2;
	PlayerIndex = RoleIndex;
	str2 = GetName().."Rêi khái chiÕn tr­êng";
	SetTask(425,0);--È¡Ïû¶áÆì×´Ì¬
	PolyMorph(-1,0,2,10,1800)--È¡Ïû¶áÆì×´Ì¬
	SetTempRevPos(1,1510*32,3289*32);--È¡ÏûÁÙÊ±ÖØÉúµã
	Msg2MSAll(5, str2);
	SetFightState(0);
	SetPunish(1);--ÉèÖÃPK³Í·£Ä£Ê½
	LockCamp(0)--½â¶³ÕóÓªÇĞ»»¹¦ÄÜ
	SetCamp(7);--»Ö¸´ÕóÓª
end;

-------------------------------------------×¼±¸Ê±¼ä-------------------------------------------------
function SeedTime()
	SetGlobalValue(5,1);--ÔÊĞí±¨ÃûÁË
	SetMissionV(1,random(2,100000));
	SetMissionV(2,0);
	SetMissionV(3,0);
--	SetMissionV(4,0);
	SetMissionV(5,0);
	SetMissionV(6,0);
	SetMissionV(7,0);
	SetMissionV(8,0);
	RevivalAllNpc();
--	SetMissionV(7,AddNpc());--°Ú³ö2¸öÍ¼ÌÚ
--	SetMissionV(8,AddNpc());
--	SetNpcLife(GetMissionV(7),1);
--	SetBuildingState(GetMissionV(7),0);
--	SetNpcLife(GetMissionV(8),1);
--	SetBuildingState(GetMissionV(8),0);
--	SetNpcLife(GetMissionV(9),1);
--	SetBuildingState(GetMissionV(9),0);
	AddGlobalCountNews("<color=green>chiÕn tr­êng Th­¬ng Chu<color> s¾p b¾t ®Çu, c¸c dòng sÜ h·y mau ®Õn <color=green>Phong ThÇn §µi<color> b¸o danh.", 3);
end;
-------------------------------------------×¼±¸Ê±¼ä-------------------------------------------------


-------------------------------------------Õ½¶·Ê±¼ä-------------------------------------------------
function BattleTime()
	SetGlobalValue(5,2);--ĞŞ¸ÄÕ½¶·×´Ì¬ÎªÕ½¶·Ê±¼ä
	local idx = 0;--±éÀúÍæ¼ÒÊ±ËùÓÃĞòºÅ
	local pidx = 0;--±éÀúÍæ¼ÒÊ±ËùÓÃĞòºÅ
	for i = 1 , 500 do --´ËÑ­»·¶Î±éÀúËùÓĞ²ÎÓëµÄÍæ¼Ò²¢¼ÇÂ¼Íæ¼ÒID±àºÅ¡£
		idx, pidx = GetNextPlayer(5,idx,0);--»ñµÃÏÂÒ»¸öÍæ¼ÒµÄ±àºÅ¡£
	 
		if (idx == 0) then 
			break;
		elseif (pidx > 0) then
			PlayerIndex = pidx;
			if 1==GetTask(423) then
				SetTempRevPos(71,1430*32,3393*32);--ÉèÖÃÁÙÊ±ÖØÉúµã
			elseif 2==GetTask(423) then
				SetTempRevPos(71,2349*32,3053*32);--ÉèÖÃÁÙÊ±ÖØÉúµã
			end;
			--SetFightState(1);--ÉèÖÃÕ½¶·×´Ì¬
			SetTask(424,0)
		end;
    end;
	--´ËÊ±ÎªGM·¢²¼ÃüÁî£¬ÕıÊ½´òÏìÕ½¶·
	Msg2MSAll(5,"TrËn chiÕn ®· b¾t ®Çu, mäi ng­êi cã thÓ b¾t ®Çu cõu s¸t!");
	AddGlobalCountNews("<color=green>ChiÕn tr­êng Th­¬ng Chu<color> ®· khai chiÕn", 3);
end;
-------------------------------------------Õ½¶·Ê±¼ä-------------------------------------------------


-------------------------------------------½±ÀøÊ±¼ä-------------------------------------------------
function BonusTime()
	SetGlobalValue(5,3);--ĞŞ¸ÄÕ½¶·×´Ì¬Îª½±ÀøÊ±¼ä
	StopMissionTimer(5,3);
	local idx = 0;  --±éÀúÍæ¼ÒÊ±ËùÓÃĞòºÅ
	local pidx = 0; --±éÀúÍæ¼ÒÊ±ËùÓÃĞòºÅ
	local winner; --Ê¤·½
	local bestSlayerNumZhou = 0; --×î¸ßÉ±ÈËÊıÖÜ
	local bestSlayerNumShang = 0; --×î¸ßÉ±ÈËÊıÉÌ
	local bestSlayerNameZhou = ""; --×î¸ßÉ±ÈËÕßÖÜ
	local bestSlayerNameShang = ""; --×î¸ßÉ±ÈËÕßÉÌ
	if (GetMissionV(3) < GetMissionV(2))then --ÅĞ±ğÊ¤·½
		winner = "<color=brown>phe Chu<color>";
		SetMissionV(5,2);
	elseif (GetMissionV(2) < GetMissionV(3))then
		winner = "<color=pink>phe Th­¬ng<color>";
		SetMissionV(5,1);
	else
		winner = "kh«ng cßn ai ";
		SetMissionV(5,0);
	end;
	for i = 1 , 500 do --±éÀúËùÓĞÍæ¼Ò
		idx, pidx = GetNextPlayer(5,0,0);
		if (idx == 0) then 
			break;
		elseif (pidx > 0) then
			PlayerIndex = pidx;
			if 2==GetTask(423)then --ÅĞ±ğÕóÓª
				if (GetTask(424)>bestSlayerNumZhou) then --Í³¼Æµ±³¡×î´óÉ±ÈËÊıµÄ¸öÈË
					bestSlayerNumZhou = GetTask(424);
					SetMissionV(6,PlayerIndex);
					bestSlayerNameZhou = GetName();
				end;
			elseif 1==GetTask(423)then
				if (GetTask(424)>bestSlayerNumShang) then --Í³¼Æµ±³¡×î´óÉ±ÈËÊıµÄ¸öÈË
					bestSlayerNumShang = GetTask(424);
					SetMissionV(6,PlayerIndex);
					bestSlayerNameShang = GetName();
				end;
			end;
------------------------------------ÖÃ»Ø×´Ì¬---------------------------------------------
			SetTask(422,0);
			SetTask(426,GetTask(426)+GetTask(424));
			SetTempRevPos(1,1510*32,3289*32);--È¡ÏûÁÙÊ±ÖØÉúµã
			LockCamp(0)--½â¶³ÕóÓªÇĞ»»¹¦ÄÜ
			SetFightState(0);--ÉèÖÃÕ½¶·Ä£Ê½
			SetPunish(1);--ÉèÖÃPK³Í·£Ä£Ê½
			SetCamp(7);
			if (1000==GetTask(421))or(2000==GetTask(421))or(3000==GetTask(421))or(4000==GetTask(421))then
				SetTask(421,1)
				SetTask(410,floor(SystemTime()/86400))
			end
------------------------------------ÖÃ»Ø×´Ì¬---------------------------------------------
			if (GetTask(423)==GetMissionV(5)) then --Ê¤·½½±Àø

				if(1==GetTask(421))or(5001==GetTask(421))then
					Msg2Player("B¹n ®· chiÕn th¾ng, hoµn thµnh nhiÖm vô! Mau quay vÒ gÆp §¹i V­¬ng nhËn phÇn th­ëng!")
					SetTask(421,2);--½±Àø
					SetTask(410,floor(SystemTime()/86400))
				end;
			end;
			SetTask(423,0);
			SetTempRevPos(1,1510*32,3289*32);--È¡ÏûÁÙÊ±ÖØÉúµã
			NewWorld(1,1510,3289); --ÍË³öµØÍ¼
			SetLogoutRV(0);
		end;
	end;
	if (0==GetMissionV(5))then
		AddGlobalCountNews("<color=green>ChiÕn tr­êng Th­¬ng Chu<color> kÕt thóc, bÊt ph©n th¾ng b¹i.", 3);
	else
		AddGlobalCountNews("<color=green>ChiÕn tr­êng Th­¬ng Chu<color> kÕt thóc, "..winner.."th¾ng lîi vÎ vang, nhËn ®­îc phÇn th­ëng!", 3);
	end;
	if 2==GetMissionV(5)then --ÅĞ±ğÊ¤·½
		if bestSlayerNameZhou~="" then
			AddGlobalCountNews("<color=green>"..bestSlayerNameZhou.."<color> giµnh chiÕn th¾ng, trë thµnh dòng sÜ ®Ö nhÊt cña trËn chiÕn nµy!",3)--»ı·ÖµÚÒ»µÄÈËµÄÏµÍ³¹ã²¥
		end
		if bestSlayerNameShang~="" then
			AddGlobalCountNews("<color=green>"..bestSlayerNameShang.."<color> chiÕn c«ng lÉy lõng! MÆc dï chiÕn b¹i nh­ng vÉn vinh vang!", 3);
		end
	elseif 1==GetMissionV(5)then
		if bestSlayerNameShang~="" then	
			AddGlobalCountNews("<color=green>"..bestSlayerNameShang.."<color> giµnh chiÕn th¾ng, trë thµnh dòng sÜ ®Ö nhÊt cña trËn chiÕn nµy!",3)
		end
		if bestSlayerNameZhou~="" then
			AddGlobalCountNews("<color=green>"..bestSlayerNameZhou.."<color> chiÕn c«ng lÉy lõng! MÆc dï chiÕn b¹i nh­ng vÉn vinh vang!", 3);--»ı·ÖµÚÒ»µÄÈËµÄÏµÍ³¹ã²¥
		end
	else
		if (bestSlayerNameZhou~="")and(bestSlayerNameShang~="") then
			AddGlobalCountNews("<color=green>"..bestSlayerNameZhou.."<color> vµ <color=green>"..bestSlayerNameZhou.."<color> bÊt ph©n th¾ng b¹i", 3);--»ı·ÖµÚÒ»µÄÈËµÄÏµÍ³¹ã²¥
		elseif bestSlayerNameZhou~="" then
			AddGlobalCountNews("<color=green>"..bestSlayerNameZhou.."<color>, trë thµnh ®Ö nhÊt dòng sÜ cña trËn nµy!", 3);--»ı·ÖµÚÒ»µÄÈËµÄÏµÍ³¹ã²¥
		elseif bestSlayerNameShang~="" then
			AddGlobalCountNews("<color=green>"..bestSlayerNameShang.."<color>, trë thµnh ®Ö nhÊt dòng sÜ cña trËn nµy!", 3);--»ı·ÖµÚÒ»µÄÈËµÄÏµÍ³¹ã²¥
		end

	end

end;
-------------------------------------------½±ÀøÊ±¼ä-------------------------------------------------


-------------------------------------------ÀäÈ´Ê±¼ä-------------------------------------------------
function CoolingTime()
	SetGlobalValue(5,0);--ĞŞ¸ÄÕ½¶·×´Ì¬Îª½áÊøÊ±¼ä
--	DelNpc(GetMissionV(7));--Çå³ı3¸öÍ¼ÌÚ
--	DelNpc(GetMissionV(8));
--	DelNpc(GetMissionV(9));
end;
-------------------------------------------ÀäÈ´Ê±¼ä-------------------------------------------------

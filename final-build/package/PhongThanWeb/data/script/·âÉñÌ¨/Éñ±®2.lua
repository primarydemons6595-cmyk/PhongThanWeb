--description: Éñ±®
--author: »ÆÁÁ
--date: 2005-04-25

-- ÈÎÎñ±äÁ¿
-- 422	³¡´Î
-- 423	ÕóÓª  1ÎªÉÌ£¬2ÎªÖÜ
-- 424	¸öÈË»ı·Ö
-- 425  ¶áÆì±êÖ¾

function main(sel)
	local tasks = 
	{
		{"ChiÕn tr­êng Th­¬ng Chu","shangzhou";show=1},
		{"Giíi thiÖu kiÕn tróc","renwu2";show=1}
	}
	SayTask(10828,tasks)
end;

function shangzhou()
	local tasks = 
	{
		{"Vµo chiÕn tr­êng","Enter";show=0},
		{"Giíi thiÖu chiÕn tr­êng","Intro";show=1}
	}
	if 50<=GetLevel() then --50¼¶ÒÔÉÏ·½¿É½øÈë
		tasks[1].show=1 
		SayTask(10829,tasks)
	else
		SayTask(10830,tasks)
	end
end

function renwu2()
	local i=random(1,17)
	local beiwen=0
	if(i==1)then
			beiwen=10302
	elseif(i==2)then
			beiwen=10303
	elseif(i==3)then
			beiwen=10304
	elseif(i==4)then
			beiwen=10305
	elseif(i==5)then
			beiwen=10306
	elseif(i==6)then
			beiwen=10307
	elseif(i==7)then
			beiwen=10308
	elseif(i==8)then
			beiwen=10309
	elseif(i==9)then
			beiwen=10310
	elseif(i==10)then
			beiwen=10311
	elseif(i==11)then
			beiwen=10312
	elseif(i==12)then
			beiwen=10313
	elseif(i==13)then
			beiwen=10314
	elseif(i==14)then
			beiwen=10315
	elseif(i==15)then
			beiwen=10316
	elseif(i==16)then
			beiwen=10317
	elseif(i==17)then
			beiwen=10318
	end;
	Talk(1,"no",beiwen)
end

function Intro()
	local i=random(1,8)
	local beiwen=""
	if(i==1)then
			beiwen=10831
	elseif(i==2)then
			beiwen=10832
	elseif(i==3)then
			beiwen=10833
	elseif(i==4)then
			beiwen=10834
	elseif(i==5)then
			beiwen=10835
	elseif(i==6)then
			beiwen=10836
	elseif(i==7)then
			beiwen=10837
	elseif(i==8)then
			beiwen=10838
	elseif(1==9)then
			beiwen=10839
	end;
	Talk(1,"no",beiwen)
end


function Enter()
	idx = SubWorldID2Idx(71); -- È·±£µØÍ¼ÔÚÕâÌ¨·şÎñÆ÷
	if (-1 == idx) then 
		do return end;
	end;
	SubWorld = idx; -- ÈÎÎñ¿ªÆô±ØĞèµÄ±äÁ¿
	if GetPK()>=88 then --ºìÃûÕß½ûÖ¹½øÈë
		Talk(1,"no",10840)--½ûÖ¹ºìÃû½øÈë
	elseif (GetTask(422)==GetMissionV(1))and(GetTask(423)==3) then
		Talk(1,"no",10841)--ÅÑÄæ³Í·£
	else
		tasks = 
		{
			{"Qu©n Th­¬ng ","Shang";show=1},
			{"Qu©n Chu ","Zhou";show=1},
		}
		SayTask(10842,tasks)
	end;
end;

function no()
		CloseDialog()
end;

function Shang()
	YuanGu(1,2);
end;

function Zhou()
	YuanGu(2,1);
end;

function  YuanGu(Camp,EnemyCamp)
	idx = SubWorldID2Idx(71); -- È·±£µØÍ¼ÔÚÕâÌ¨·şÎñÆ÷
	if (-1 == idx) then 
		do return end;
	end;
	SubWorld = idx; -- ÈÎÎñ¿ªÆô±ØĞèµÄ±äÁ¿
	local CampInfo = {"Th­¬ng ","Chu "}; 

	if (1==GetGlobalValue(5)) then--±¨ÃûÆÚ
			if (GetTask(422)==GetMissionV(1)) then --µôÏßÖØ½ø
				if (Camp~=GetTask(423)) then 
					Talk(1,"no","B¹n gia nhËp "..CampInfo[Camp].."kh«ng ph¶i phe cña m×nh! Trong qu©n ®éi sao cã thÓ ®ïa giìn!")
				else
					if 1==GetTask(423) then
						SetTempRevPos(71,1430*32,3393*32);--ÉèÖÃÁÙÊ±ÖØÉúµã
					elseif 2==GetTask(423) then
						SetTempRevPos(71,2349*32,3053*32);--ÉèÖÃÁÙÊ±ÖØÉúµã
					end;
					SetFightState(0)--ÉèÖÃÕ½¶·ÀàĞÍÎª·ÇÕ½¶·×´Ì¬
					SetCamp(Camp)--ÉèÖÃÕóÓª
					LockCamp(1);--¶³½áÕóÓªÇĞ»»¹¦ÄÜ
					SetPunish(0);--ÉèÖÃPK³Í·£Ä£Ê½
					AddMSPlayer(5,Camp)--¼ÓÈëÈÎÎñ×´Ì¬ £¨ÈÎÎñ±àºÅ£¬ÕóÓª£©
					SetLogoutRV(1)--ÏÂÏßÖØÉÏ·½Ê½
					SetTask(422,GetMissionV(1))--ÉèÖÃÈÎÎñ±äÁ¿,¼ÇÂ¼³¡´Î¡¢ÕóÓª
					SetTask(423,Camp)
					Sendpayer(Camp)
					CloseDialog()
				end;
			else
				if (GetMSPlayerCount(5,Camp)>=200)or (GetMissionV(6+Camp)>=220) then --ÈËÊıÒÑÂú
					Talk(1,"no",10843)
				elseif GetMissionV(6+Camp)-GetMissionV(6+EnemyCamp)>20 then --¾ùºâÈı·½ÈËÊı
					Talk(1,"no",10844)
				else
					if (10==GetTask(420))or(30==GetTask(420)) then
						SetTask(423,Camp+10);
						MsgBox("§¼ng cÊp cña b¹n ë chiÕn tr­êng Th­¬ng Chu ®· ®¹t cÊp 10, miÔn phİ vµo chiÕn tr­êng, b¹n cã muèn vµo kh«ng?","yes_1","no")
					elseif GetCash() < 50000 then
						Talk(1,"no",10845) --Ç®²»¹»µÄÌáÊ¾
					else
						SetTask(423,Camp+10);
						MsgBox("Ta cã thÓ gióp ng­¬i vµo chiÕn tr­êng nh­ng ph¶i tèn 5 v¹n. Vµo chø?","yes_1","no")
					end;
				end;
			end;
	elseif (2==GetGlobalValue(5)) then--Õ½¶·ÆÚ
		if (GetTask(422)~=GetMissionV(1))then
			Talk(1,"no",10847)
		else--µôÏßÖØ½ø
			if (Camp~=GetTask(423))then
				Talk(1,"no","B¹n gia nhËp "..CampInfo[Camp].."kh«ng ph¶i phe cña m×nh! Trong qu©n ®éi sao cã thÓ ®ïa giìn!")
			else
				if 1==GetTask(423) then
					SetTempRevPos(71,1430*32,3393*32);--ÉèÖÃÁÙÊ±ÖØÉúµã
				elseif 2==GetTask(423) then
					SetTempRevPos(71,2349*32,3053*32);--ÉèÖÃÁÙÊ±ÖØÉúµã
				end;			
				SetCamp(Camp)--ÉèÖÃÕóÓª
				LockCamp(1);--¶³½áÕóÓªÇĞ»»¹¦ÄÜ
				SetPunish(0);--ÉèÖÃPK³Í·£Ä£Ê½
				AddMSPlayer(5,Camp)--¼ÓÈëÈÎÎñ×´Ì¬ £¨ÈÎÎñ±àºÅ£¬ÕóÓª£©
				SetLogoutRV(1)--ÏÂÏßÖØÉÏ·½Ê½
				SetTask(422,GetMissionV(1))--ÉèÖÃÈÎÎñ±äÁ¿,¼ÇÂ¼³¡´Î¡¢ÕóÓª
				SetTask(423,Camp)
				Sendpayer(Camp)--´«ËÍÈËÎï
				CloseDialog()
			end;
		end;
	elseif (3==GetGlobalValue(5))then--½±ÀøÆÚ
		if (GetTask(422)~=GetMissionV(1))or(GetTask(423)~=GetMissonV(5))then
			Talk(1,"no",10848)
		else--µôÏßÖØ½ø
			if (Camp~=GetTask(423)) then 
				Talk(1,"no","B¹n gia nhËp "..CampInfo[Camp].."kh«ng ph¶i phe cña m×nh! Trong qu©n ®éi sao cã thÓ ®ïa giìn!")
			else
				if 1==GetTask(423) then
					SetTempRevPos(71,1430*32,3393*32);--ÉèÖÃÁÙÊ±ÖØÉúµã
				elseif 2==GetTask(423) then
					SetTempRevPos(71,2349*32,3053*32);--ÉèÖÃÁÙÊ±ÖØÉúµã
				end;			
				SetCamp(Camp)--ÉèÖÃÕóÓª
				LockCamp(1);--¶³½áÕóÓªÇĞ»»¹¦ÄÜ
				AddMSPlayer(5,Camp)--¼ÓÈëÈÎÎñ×´Ì¬ £¨ÈÎÎñ±àºÅ£¬ÕóÓª£©
				SetLogoutRV(1)--ÏÂÏßÖØÉÏ·½Ê½
				SetTask(422,GetMissionV(1))--ÉèÖÃÈÎÎñ±äÁ¿,¼ÇÂ¼³¡´Î¡¢ÕóÓª
				SetTask(423,Camp)
				Sendpayer(Camp)--´«ËÍÈËÎï
				CloseDialog()
			end;
		end;
	else 
		Talk(1,"no",10848) 
	end;
end;

function yes_1()
	local Camp;

		idx = SubWorldID2Idx(71); -- È·±£µØÍ¼ÔÚÕâÌ¨·şÎñÆ÷
	if (-1 == idx) then 
		do return end;
	end;
	SubWorld = idx; -- ÈÎÎñ¿ªÆô±ØĞèµÄ±äÁ¿
	Camp = GetTask(423)-10;
	if Camp==1 then
		EnemyCamp=2
	else
		EnemyCamp=1
	end

	if (GetMSPlayerCount(5,Camp)>=200)or (GetMissionV(6+Camp)>=220) then --ÈËÊıÒÑÂú
		Talk(1,"no",10843)
	elseif GetMissionV(6+Camp)-GetMissionV(6+EnemyCamp)>20 then --¾ùºâÈı·½ÈËÊı
		Talk(1,"no",10844)
	else
		if (GetTask(420)~=10)and(GetTask(420)~=30)then--Õ½³¡µÈ¼¶10¼¶Ãâ·Ñ½øÈë
			Pay(50000);--ÊÕÈ¡·ÑÓÃ
		end
		if (1~=GetTask(421))and(2~=GetTask(421))then
			SetTask(421,0)
		end
		SetMissionV(6+Camp,GetMissionV(6+Camp)+1);--¼ÇÂ¼ÈËÊı
		SetTask(424,0);--µ¥³¡µÃ·ÖÇåÁã
		SetFightState(0);--ÉèÖÃÕ½¶·ÀàĞÍÎª·ÇÕ½¶·×´Ì¬
		SetCamp(Camp);--ÉèÖÃÕóÓª
		LockCamp(1);--¶³½áÕóÓªÇĞ»»¹¦ÄÜ
		SetPunish(0);--ÉèÖÃPK³Í·£Ä£Ê½
		AddMSPlayer(5,Camp);--¼ÓÈëÈÎÎñ×´Ì¬ £¨ÈÎÎñ±àºÅ£¬ÕóÓª£©
		SetLogoutRV(1);--ÏÂÏßÖØÉÏ·½Ê½
		SetTask(422,GetMissionV(1));--ÉèÖÃÈÎÎñ±äÁ¿,¼ÇÂ¼³¡´Î¡¢ÕóÓª
		SetTask(423,Camp);
		Sendpayer(Camp)--´«ËÍÈËÎï
		CloseDialog();
	end;
end;

function Sendpayer(Camp)
	local RandomPosSeed;--Ëæ»úÊı
	RandomPosSeed = random(1,3);
	PolyMorph(-1,0,2,10,1800)--È¡Ïû¶áÆì¡¢±äÉí×´Ì¬
	SetTask(425,0);--È¡Ïû¶áÆì×´Ì¬
	CancelMedicineEffect()--È¡ÏûÌ«ÇåÏÉµ¤Ğ§¹û
	if 1==Camp then
		if 1==RandomPosSeed then
			NewWorld(71,1430,3393)--´«ËÍÈËÎï
		elseif 2==RandomPosSeed then
			NewWorld(71,1439,3417)--´«ËÍÈËÎï
		else
			NewWorld(71,1442,3399)--´«ËÍÈËÎï
		end;
	else
			if 1==RandomPosSeed then
			NewWorld(71,2349,3053)--´«ËÍÈËÎï
		elseif 2==RandomPosSeed then
			NewWorld(71,2325,3053)--´«ËÍÈËÎï
		else
			NewWorld(71,2320,3017)--´«ËÍÈËÎï
		end;
	end;
end;

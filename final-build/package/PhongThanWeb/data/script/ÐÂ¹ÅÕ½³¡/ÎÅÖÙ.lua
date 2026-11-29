--description: ÎÅÖÙ
--author: »ÆÁÁ
--date: 2005-04-27

-- Mission ±äÁ¿£º
-- 1	³¡´Î´úºÅ
-- 2	ÖÜ¾üµÃ·Ö
-- 3	ÉÌ¾üµÃ·Ö
-- 5	Ê¤Àû·½
-- 6	×î¸ßµÃ·Ö¸öÈËID
-- 7	ÖÜ¾üÍ¼ÌÚNPCIDX
-- 8	ÉÌ¾üÍ¼ÌÚNPCIDX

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

function main()
	local lastday=floor(SystemTime()/86400)
	local tasks =
	{
		{"VŞ quèc lËp c«ng","renwu";show=0},
		{"ChiÕn tr¹ng","zhankuang";show=1},
		{"C«ng tr¹ng","jifen";show=1},
		{"VÒ thµnh d­ìng søc","leave";show=1}
	}
	if (lastday~=GetTask(410))and(1~=GetTask(421))and(2~=GetTask(421)) then
		tasks[1].show=1;
	end;
	if (1==GetTask(425))and(1==GetTask(423)) then
		SetTask(425,0);
		SetTask(424,GetTask(424)+10);
		SetMissionV(3,GetMissionV(3)+5);
		PolyMorph(-1,0,2,10,1800)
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
				if (w==w1)and(GetTask(423)==oldCamp) then
	----------------------------------------------------------------------
					if (GetTask(421)>2000)and(GetTask(421)<3000)then
						SetTask(421,GetTask(421)-1)
						if (2000==GetTask(421))then
							TopMessage("Hoµn thµnh nhiÖm vô ®o¹t cê.")
						end
					end
				end
	----------------------------------------------------------------------
			end
			PlayerIndex=oldPlayer
		else
			-- ÎŞ¶ÓÎé
	----------------------------------------------------------------------
				if (GetTask(421)>2000)and(GetTask(421)<3000) then
					SetTask(421,GetTask(421)-1)
					if (2000==GetTask(421))then
						TopMessage("Hoµn thµnh nhiÖm vô ®o¹t cê.")
					end
				end
	----------------------------------------------------------------------
		end;	
		Msg2MSAll(5,GetName().."®o¹t ®­îc So¸i cê phe Chu. ThËt kh«ng hæ danh Anh hïng!")--·¢ËÍÏûÏ¢
		Talk(1,"no",10850)--½»»¹ÆìÖÄ
	else
		SayTask(10851,tasks);
	end;
end;

function zhankuang()
	if GetMissionV(3)<=GetMissionV(2) then
		Talk(1,"no","T×nh h×nh hiÖn t¹i: Th­¬ng th¾ng <color=red>"..GetMissionV(3).."<color>, Chu th¾ng <color=red>"..GetMissionV(2).."<color>, t×nh h×nh bÊt lîi cho ta.")
	else
		Talk(1,"no","T×nh h×nh hiÖn t¹i: Th­¬ng th¾ng <color=red>"..GetMissionV(3).."<color>, Chu th¾ng <color=red>"..GetMissionV(2).."<color>, thõa th¾ng x«ng lªn!")
	end;
end;

function jifen()
	Talk(1,"no","Thµnh tİch cña b¹n <color=red>"..GetTask(424).."<color>, chØ cÇn b¹n dòng c¶m, sÏ cã phÇn th­ëng xøng ®¸ng.")
end;

function leave()
	MsgBox(10852,"yes","no")
end;

function yes()
	Talk(1,"out",10853)
end;

function out()
	CloseDialog();
	NewWorld(1,1510,3289); --ÍË³öµØÍ¼
	SetLogoutRV(0);
end

function   no()
	CloseDialog();
end;

function renwu()	--ÉÌÖÜÕ½³¡×¨ÓĞµÈ¼¶ÈÎÎñÁìÈ¡
	local msremain
	if (0==GetTask(421)) then
		MsgBox("§¹i tr­îng phu vŞ quèc quªn th©n! Ta cã lÖnh tiÔn trong tay, ng­¬i d¸m kh«ng chÊp hµnh?","accmission","no")
	else
		if (2000>GetTask(421))and(GetTask(421)>1000) then--Õ¶Ê×
			msremain = GetTask(421)-1000 
			Talk(1,"no","B¹n ®· cã lÖnh tiÔn, cÇn ph¶i h¹ <color=green>"..msremain.."<color> ®èi thñ míi hoµn thµnh nhiÖm vô.")
		elseif (3000>GetTask(421))and(GetTask(421)>2000) then--¶áÆì
			msremain = GetTask(421)-2000 
			Talk(1,"no","B¹n cÇn ph¶i ®o¹t <color=green>"..msremain.."<color> qu©n kú míi hoµn thµnh nhiÖm vô.")
		elseif (4000>GetTask(421))and(GetTask(421)>3000) then--´İ»ÙÍ¼ÌÚ
			msremain = GetTask(421)-3000 
			Talk(1,"no","B¹n ®· cã qu©n lÖnh trong tay, cÇn ph¶i ph¸ <color=green>"..msremain.."<color> lÇn vËt tæ cña ®èi ph­¬ng, míi hoµn thµnh nhiÖm vô.")
		elseif (5000>GetTask(421))and(GetTask(421)>4000) then--É±ËÀ¶Ô·½¶áÆìÊ¿±ø
			msremain = GetTask(421)-4000 
			Talk(1,"no","B¹n ®· cã qu©n lÖnh trong tay, cÇn ph¶i h¹ <color=green>"..msremain.."<color> th¸m qu©n míi hoµn thµnh nhiÖm vô.")
		elseif (GetTask(421)>=5000) then--»ñÊ¤
			Talk(1,"no","B¹n ®· cã qu©n lÖnh, h·y lµ ng­êi tiªn phong, nhÊt ®Şnh phe ta sÏ <color=green>th¾ng lîi<color>")
		else
			Talk(1,"no","Ng­¬i ®· lËp nhiÒu c«ng tr¹ng, ngµy kh¶i hoµn trë vÒ §¹i V­¬ng sÏ träng th­ëng.")
		end
	end

end;

function accmission()
	local RootProb=			--¸ÅÂÊ3Î¬Êı×é£¬¶ÔÓ¦ÓÚÈÎÎñ¸ÅÂÊÉè¶¨±í
	{
		{{60,1,1},{0,0,0},{0,0,0},{0,0,0}},
		{{20,1,5},{20,1,1},{0,0,0},{0,0,0}},
		{{24,5,15},{18,1,4},{0,0,0},{12,1,1}},
		{{24,10,30},{12,3,6},{0,0,0},{18,2,2}},
		{{18,25,50},{12,5,8},{6,1,1},{12,3,3}},
		{{18,30,60},{12,8,10},{12,1,1},{12,4,4}},
		{{30,40,70},{6,8,12},{6,1,1},{12,5,5}},
		{{6,40,80},{30,10,15},{6,1,1},{12,5,5}},
		{{6,50,90},{6,10,15},{6,1,1},{12,5,5}},
		{{0,0,0},{0,0,0},{60,1,1},{0,0,0}},
		{{30,50,100},{15,10,25},{6,1,1},{6,10,10}}
	}
	if (20>GetTask(420))then
		SetTask(420,GetTask(420)+20)
	end
	local Prob=RootProb[GetTask(420)-19]
	local seed=random(1,60)
	if(seed<=Prob[1][1])then
		seed=random(Prob[1][2],Prob[1][3])
		SetTask(421,1000+seed)--Õ¶Ê×
		MsgBox("Ng­¬i h·y lµ ng­êi tiªn phong, h¹ <color=green>"..seed.."<color>, nÕu lËp nhiÒu c«ng tr¹ng, ngµy kh¶i hoµn trë vÒ §¹i V­¬ng sÏ träng th­ëng.","no")
	elseif(seed<=Prob[1][1]+Prob[2][1])then
		seed=random(Prob[2][2],Prob[2][3])
		SetTask(421,2000+seed)--¶áÆì
		MsgBox("Ng­¬i h·y lµ ng­êi tiªn phong! §o¹t ®­îc <color=green>"..seed.."<color>, nÕu lËp nhiÒu c«ng tr¹ng, ngµy kh¶i hoµn trë vÒ §¹i V­¬ng sÏ träng th­ëng.","no")
	elseif(seed<=Prob[1][1]+Prob[2][1]+Prob[3][1])then
		seed=random(Prob[3][2],Prob[3][3])
		SetTask(421,3000+seed)--´İ»ÙÍ¼ÌÚ
		MsgBox("Ng­¬i h·y lµ ng­êi tiªn phong, ph¸ hñy <color=green>"..seed.."<color>, nÕu lËp nhiÒu c«ng tr¹ng, ngµy kh¶i hoµn trë vÒ §¹i V­¬ng sÏ träng th­ëng.","no")
	elseif(seed<=Prob[1][1]+Prob[2][1]+Prob[3][1]+Prob[4][1])then
		seed=random(Prob[4][2],Prob[4][3])
		SetTask(421,3000+seed)--É±ËÀ¶Ô·½¶áÆìÊ¿±ø
		MsgBox("Th¸m qu©n cña ®èi ph­¬ng ®· nhiÒu lÇn ®o¹t cê cña phe ta! Ng­¬i h·y h¹ <color=green>"..seed.."<color>, nÕu lËp nhiÒu c«ng tr¹ng, ngµy kh¶i hoµn trë vÒ §¹i V­¬ng sÏ träng th­ëng.","no")
	else
		SetTask(421,5001)--»ñÊ¤
		MsgBox("Ng­¬i lµ ng­êi tiªn phong, giµnh ®­îc <color=green>th¾ng lîi<color>, lËp nhiÒu c«ng tr¹ng. Ta sÏ bÈm b¸o víi §¹i V­¬ng träng th­ëng.","no")
	end

end

function notice()
	Msg2Player("B¹n nhËn nhiÖm vô tham gia chiÕn tr­êng Th­¬ng Chu.")
	Msg2Player("B¹n ph¶i hoµn thµnh nhiÖm vô chiÕn tr­êng Th­¬ng Chu, kh«ng ®­îc rêi khái tr­íc giê kÕt thóc, nÕu kh«ng xem nh­ tù hñy bá nhiÖm vô.")
	CloseDialog()
end

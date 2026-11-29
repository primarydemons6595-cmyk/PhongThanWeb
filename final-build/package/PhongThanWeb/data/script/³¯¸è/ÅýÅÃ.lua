--description: ÅıÅÃ
--author: yichuan
--date: 2005/3/10

function main(sel)
			tasks =
			{
				 {"§æi mÇm","duihuan";show=0},
				 {"Hñy bá","quxiao";show=0},
				 {"C©y thÇn bİ","zhishu";show=1}
			}
			if(GetLevel()>=35)then
					if (GetTask(815)==0) then
						tasks[1].show=1
					else
						tasks[2].show=1
					end
			end;

				SayTask(11119,tasks)
end;

function no()
		CloseDialog()
end;

function zhishu()
		Talk(1,"zhishunext","Nghe nãi <color=green>NhŞ Lang ThÇn<color> ë Diªu Tr× cã mÇm c©y thÇn bİ nh­ng kh«ng biÕt c¸ch trång. NÕu ng­¬i mang ®­îc mÇm c©y vÒ, ta sÏ cã c¸ch.")
end;

function zhishunext()
		Talk(1,"zhishusec","§îi ta lµm cho h¹t n¶y mÇm, ng­¬i ®Õn Ngäc H­ Cung t×m <color=green>Linh B¶o ®¹i ph¸p s­<color> nhê t­íi n­íc, <color=green>Sïng øng B­u<color> ë Sïng Thµnh ®¹i doanh b¾t s©u, <color=green>Cao Gi¸c<color> ë Xi V­u Mé bãn ph©n ®Ó mÇm tr­ëng thµnh nhanh h¬n.")
end;

function zhishusec()
		Talk(1,"zhishulast","Sau khi c©y lín cã thÓ mang ®Õn <color=green>B¸ Gi¸m<color> ë Phong ThÇn §µi, «ng ta sÏ dùa theo <color=green>®é tr­ëng thµnh cña c©y<color> ®Ó ban th­ëng!")
end;

function zhishulast()
		Talk(1,"no","Mçi ngµy trång mét c©y cã thÓ nhËn ®­îc kinh nghiÖm x5. NÕu ng­¬i cã <color=green>Ngäc H­ Lé<color> mÇm c©y sÏ tİnh thªm <color=green>2 ®iÓm tr­ëng thµnh<color> vµ phÇn th­ëng còng phong phó h¬n. Mçi ngµy ta chØ gióp ng­¬i trång ®­îc <color=green>3 c©y<color>.")
end;


function quxiao()
		MsgBox("NÕu ng­¬i kh«ng muèn trång còng kh«ng sao. Ng­¬i x¸c ®Şnh bá mÇm c©y nµy ph¶i kh«ng?","yes","no")
end;

function yes()
	if (GetTask(804)==1) then
		if(HaveEventItem(49)>=1)then
			DelEventItem(49)
		end
	elseif (GetTask(804)==2) then
		if(HaveEventItem(164)>=1)then
			DelEventItem(164)
		end
	end
	SetTask(320,0)--Á`¦¸¼Æ
	SetTask(321,0)--¼å¤ô©Ò»İ§÷®Æ
	SetTask(322,0)--¬IªÎ©Ò»İ§÷®Æ
	SetTask(323,0)--§ìÂÎ©Ò»İªkÄ_
	SetTask(324,0)--¼å¤ô¥¢±Ñ²v
	SetTask(325,0)--¬IªÎ¥¢±Ñ²v
	SetTask(326,0)--§ìÂÎ¥¢±Ñ²v
	SetTask(327,0)--¦¨ªø«×
	SetTask(815,0)--»¡©úºØ¾ğµ²§ô
	SetTask(813,2)--ªí¥Ü²Ä¤@Àôµ²§ô
	SetTask(804,0)
	MsgBox("Ng­¬i ®· tõ chèi viÖc ch¨m sãc mÇm c©y nµy. Sau nµy khi cã h¹t cø ®Õn t×m ta!","no")
end;



function duihuan()
			tasks =
			{
				 {"MÇm b×nh th­êng","renwu";show=1},
				 {"MÇm ®Æc biÖt","shenqi";show=1}
			}

				SayTask("Nghe nãi <color=green>Ngäc H­ Lé<color> cã thÓ gióp <color=green>mÇm ®Æc biÖt<color> ph¸t triÓn tèt h¬n",tasks)
end;

function  renwu()
		if(HaveEventItem(48)>=1)and(GetCash()>=10000)then
			local LQLastTime=GetTask(816)--°O¿ı¨C¤Ñ²Ä¤@¦¸»â¨úºØ¤lªº®É¶¡
			local NowTime=SystemTime()
			if (floor(NowTime/86400)>floor(LQLastTime/86400)) then
				SetTask(813,1)--°O¿ı²Ä¤@Àô
			else
				SetTask(813,0)
			end
			DelEventItem(48)
			Pay(10000)
			AddEventItem(49)
			Talk(1,"no",11120)
			SetTask(815,1)
			SetTask(804,1)
			SetTask(816,NowTime)
		else
						Talk(1,"no",11121)
		end;
end;


function  shenqi()
	local ZZLastTime=GetTask(814)--°O¿ı¨C¤Ñ²Ä¤@¦¸»â¨ú¯«©_ºØ¤lªº®É¶¡
	local LQLastTime=GetTask(816)--°O¿ı¨C¤Ñ²Ä¤@¦¸»â¨úºØ¤lªº®É¶¡
	local NowTime=SystemTime()
	if (floor(NowTime/86400)>floor(ZZLastTime/86400)) then
		if(HaveEventItem(48)>=1) and (GetCash()>=10000) and ((FindAValidIBItem(8,173,2,0))>=1) then
			DelEventItem(48)
			Pay(10000)
			AddEventItem(164)
			Talk(1,"no","§©y lµ <color=green>mÇm ®Çu tiªn<color>. Ng­¬i ®· nhËn ®­îc <color=green>2 ®iÓm tr­ëng thµnh<color>!")
			CostIBItem(FindAValidIBItem(8,173,2,0))
			SetTask(815,1)
			SetTask(327,2) --¯«©_¾ğ­]¡Aªì©l¦¨ªø«×¼W¥[2
			SetTask(814,NowTime)
			SetTask(805,1)
			if (floor(NowTime/86400)>floor(LQLastTime/86400)) then
				SetTask(813,1)
				SetTask(816,NowTime)
			else
				SetTask(813,0)
			end
			SetTask(804,2)
		else
			Talk(1,"jixu","§Ó ®æi <color=green>mÇm ®Æc biÖt<color> cÇn ph¶i cã <color=green>h¹t thÇn bİ<color>, <color=green>Ngäc H­ Lé<color> céng thªm <color=green>10000 l­îng<color>.")
		end;
	elseif (floor(NowTime/86400)==floor(ZZLastTime/86400)) and (GetTask(805)<3) then
		if(HaveEventItem(48)>=1) and (GetCash()>=10000) and (FindAValidIBItem(8,173,2,0)>=1) then
			DelEventItem(48)
			Pay(10000)
			AddEventItem(164)
			CostIBItem(FindAValidIBItem(8,173,2,0))
			SetTask(815,1)
			SetTask(327,2) --¯«©_¾ğ­]¡Aªì©l¦¨ªø«×¼W¥[2
			SetTask(814,NowTime)
			SetTask(805,GetTask(805)+1)
			SetTask(804,2)
			Talk(1,"no","§©y lµ mÇm thø <color=green>"..GetTask(805).."<color>. Ng­¬i nhËn ®­îc <color=green>2 ®iÓm tr­ëng thµnh<color>!")
		else
			Talk(1,"jixu","§Ó ®æi <color=green>mÇm ®Æc biÖt<color> cÇn ph¶i cã <color=green>h¹t thÇn bİ<color>, <color=green>Ngäc H­ Lé<color> céng thªm <color=green>10000 l­îng<color>.")
		end;
	elseif (floor(NowTime/86400)==floor(ZZLastTime/86400)) and (GetTask(805)>=3) then
		Talk(1,"no","Mçi ngµy ta chØ gióp ng­¬i trång ®­îc 3 mÇm ®Æc biÖt, mai h·y quay l¹i!")
	end
end;

function jixu()
		Talk(1,"no","Mçi ngµy ta chØ ®æi ®­îc <color=red>3 c©y<color> ®Æc biÖt! H«m nay ng­¬i ®· ®æi <color=green>"..GetTask(805).."<color>!")
end;
--description: ¶þÊ®°ËÐÇËÞ---³öÊÛ½Å±¾
--author: chensong
--date: 2004/7/22


function main()
		if (IsDrawing() ==1) then
				Lottery()
		else
			tasks = 
			{
				 {"Chän ","shi";show=1},
				 {"T×m hiÓu","liaojie";show=1}
			}
		Talk(1,"no","Vµo 8 giê tèi mçi ngµy, 4 trong 28 v× Tinh tó sÏ xuÊt hiÖn ë Thiªn giíi chóc phóc cho mäi ng­êi. Ng­¬i cã thÓ tham gia ®o¸n tªn cña 4 v× Tinh tó ®ã. SÏ cã nhiÒu niÒm vui bÊt ngê!")--¹¦ÄÜÔÝÊ±¹Ø±Õ
		--SayTask("ÐÇ¹Ù£º×ÔÉÏ¹Å¿ªÊ¼£¬¾ÅÌìÖ®ÉÏ¾ÍÓÐÁË¶þÊ®°ËÐÇËÞ£¬ËûÃÇÃ¿Ìì¶¼»áÓÐËÄÈËÂÖÁ÷×¢ÊÓ×Å¾ÅÌìÖ®ÏÂµÄ¾ÅÖÝÖ®µØ¡£²¢ÇÒ»áÔÚÃ¿ÌìµÄÐçÊ±£¨Ã¿Íí8µã£©³öÏÖÔÚÌì¼Ê£¬¹©ÈËÃÇÆí¸£¡£Èç¹ûÄãÊÇÓÐÔµÈËµÄ»°£¬ÄÜÔ¤ÏÈÖªµÀÕâËÄÎ»ÐÇËÞµÄÃû×Ö£¬Äã»¹ÄÜµÃµ½ÕâËÄÎ»ÐÇËÞµÄ¾ì¹Ë¡£",tasks)
		end;
end;


function liaojie()
	Talk(4,"liaojie1","Bèn ph­¬ng tæng céng 28 v× Tinh tó. 1:phÝa §«ng cã Th­¬ng Long: Gi¸c, Cang, §ª, Phßng, T©m, VÜ, Ky.","2:PhÝa B¾c cã HuyÒn Vâ: §Èu, Ng­u, N÷, H­, Nguy, ThÊt, BÝch.","3:T©y B¾c cã B¹ch Hæ: Khuª, L©u, VÞ, M·o, TÊt, Tuy, Tham.","4:PhÝa Nam cã Chu T­íc: TØnh, Quû, LiÔu, Tinh, Tr­¬ng, Dùc, ChÈn.")
end;

function liaojie1()
	Talk(1,"liaojie2","ChØ cÇn chän ra tªn 4 vÞ Tinh tó sÏ xuÊt hiÖn vµo giê TuÊt tèi nay. §­¬ng nhiªn, ng­¬i cã thÓ trong 1 lÇn chän ®­îc nhiÒu tªn nh­ng sÏ tèn tiÒn cµng nhiÒu.")
end;

function liaojie2()
	Talk(1,"no","§Õn giê TuÊt mçi tèi, ta sÏ xem thiªn t­îng vµ b¸o tªn cña Tinh tó. NÕu ng­¬i dù b¸o ®óng tªn cña 4 hoÆc 3 vÞ sÏ nhËn ®­îc Phóc lµnh cña hä. Lóc ®ã, ta sÏ b¸o cho ng­¬i ®Õn. Nh­ng nhí ®õng bao giê ®Õn trÔ!")
end;



function shi()
	if (GetLevel()>=11)then
	CloseDialog()
		Lottery()
	else
		Talk(1,"no","Ng­¬i cã hiÓu biÕt vÒ tinh tó trªn trêi kh«ng#¿")
	end;
end;


function PickUp()
		CloseDialog()
end;


--ÖÐ½±º¯Êý,level±íÊ¾ÖÐ½±µÈ¼¶4Í·½±,3¶þ½±,2£¬1£¬0²»ÖÐ½±

function Winning(level)
	local    thisearn=GetTask(135)
	i=Jackpot()
	n1=WinnerCount(4)
	money1=i*0.5/n1
	n2=WinnerCount(3)
	money2=i*0.3/n2
	if  (level == 4) then		-- Í·½±
		name=GetName()
		Talk(1,"no","Chóc mõng ng­¬i ®· ®o¸n tróng toµn bé tªn cña 4 vÞ Tinh tó h«m nay. Xin nhËn lÊy phóc lµnh cña tinh tó ban cho .")
		Earn(money1)
		SetTask(135,thisearn+money1)
		Msg2Player("B¹n ®· ®o¸n ®óng tªn cña 4 v× Tinh tó, nhËn ®­îc Phóc lµnh")
		AddGlobalCountNews(""..name.."B¹n ®· dù ®o¸n tªn cña 4 v× Tinh tó, nhËn ®­îc "..money1..".",3)
	elseif (level == 3) then		-- ¶þµÈ½±
		name=GetName()
		Talk(1,"no","Chóc mõng ng­¬i ®· ®o¸n ®óng tªn cña 3 v× Tinh tó h«m nay. H·y nhËn lÊy phóc lµnh!")
		Earn(money2)
		SetTask(135,thisearn+money2)
		Msg2Player("B¹n ®· ®o¸n ®óng tªn cña 3 v× Tinh tó, nhËn ®­îc Phóc lµnh")
		AddGlobalCountNews(""..name.."B¹n ®· dù ®o¸n tªn cña 4 v× Tinh tó, nhËn ®­îc "..money2..".",3)
	else		-- ÆäËûµÈ¼¶½±
		Talk(1,"no","Xin lçi! Ng­¬i ®o¸n ®óng qu¸ Ýt, Tinh tó thÊy ng­¬i ch­a ®ñ thµnh t©m, ng­¬i ch­a ®­îc ban phóc lµnh.")
	end;
end;

function no()
		CloseDialog()
end;

--description: ÒÄ×åÅ®×Ó
--author: yangfeng
--date: 2005/10/20

function main()
	strings={
		"TiÓu n÷ ngµy ngµy ®Õn ®©y h¸i thuèc, h«m nay bŞ qu¸i thó c¾n träng th­¬ng. Hu! Hu! Xin cøu m¹ng!",
		"<color=green>"..GetName().."<color>: §õng qu¸ ®au lßng! Ta cã thÓ gióp g× cho c« n­¬ng kh«ng?",
		"ChØ cã <color=yellow>qu¶ Nh©n S©m<color> míi cã thÓ ch÷a trŞ ®­îc vÕt th­¬ng nµy. Xin h·y gióp tiÓu n÷ ®i t×m nã!"
		}
	if(GetTask(597)==14)then
		tasks = 
		{
		 {"Trang kÕ","main";show=0},
		 {"Cøu thiÕu n÷ Di téc","jiuren";show=0},
		}
		local sel=GetTask(595)+1
		if(sel<=2)then
			tasks[1].show=1;
		end;
		if(sel==3)then
			tasks[2].show=1;
		end;
		SayTask(strings[sel],tasks)
		if(sel<=2)then
			SetTask(595,GetTask(595)+1)
		end;
	elseif(GetTask(597)==300)then
		if(HaveNormalItem(3,81,0,0)>=1)then
			huojiu()
		else
			Talk(1,"no","ChØ cã <color=yellow>qu¶ Nh©n S©m<color> míi cã thÓ ch÷a trŞ ®­îc vÕt th­¬ng, nÕu kh«ng ta ®µnh ph¶i ph¬i th©y ngoµi ®ång. Hu...hu...hu…Xin cøu m¹ng!")
		end;
	else
		Talk(1,"no","Con ®­êng phİa tr­íc dµy ®Æc ch­íng khİ, nÕu kh«ng quen rÊt dÔ l¹c ®­êng.")
	end;
end;

function jiuren()
	SetTask(597,300)
	TaskNote(35,15)
	Msg2Player("§­a qu¶ Nh©n S©m cho thiÕu n÷ Di téc.")
	SetTask(595,0)
	Talk(1,"no","<color=green>"..GetName().."<color>: C« n­¬ng yªn t©m, ta sÏ lËp tøc ®i t×m Nh©n S©m vÒ!")
end;

function huojiu()
	strings={
		"<color=green>"..GetName().."<color>: §©y lµ qu¶ Nh©n S©m c« cÇn.",
		"§óng lµ Nh©n S©m, ®a t¹ ©n nh©n! Nh­ng sao ng­êi l¹i kh«ng vui?",
		"<color=green>"..GetName().."<color>: Ta ®ang mang träng tr¸ch ph¶i b¨ng qua khu rõng nµy, nh­ng xem ra nguy hiÓm qu¸!",
		"¢n nh©n ®õng lo! §¬n d­îc nµy cã thÓ gióp ng­êi v­ît qua ch­íng khİ!",
		"<color=green>"..GetName().."<color>: Th× ra c« n­¬ng cã lo¹i d­îc nµy, t¹i h¹ cßn cã nhiÒu viÖc ph¶i cÇn ®Õn! Kh«ng kh¸ch s¸o!",
		"Cã duyªn chóng ta sÏ gÆp l¹i! Xin h·y b¶o träng!"
		}
	if(HaveNormalItem(3,81,0,0)>=1)then
		tasks = 
		{
		 {"Trang kÕ","huojiu";show=0},
		 {"Xuyªn ch­íng","stepnext";show=0},
		}
		local sel=GetTask(595)+1
		if(sel<=5) then
			tasks[1].show=1;
		end;
		if(sel==6) then
			tasks[2].show=1;
		end;
		SayTask(strings[sel],tasks)
		if(sel<=5)then
			SetTask(595,GetTask(595)+1)
		end;
	end;
end;

function stepnext()
	if(HaveNormalItem(3,81,0,0)>=1)then
		DelNormalItem(3,81,0,0)
		AddCredit(5)--ÉùÍû½±Àø
		local exp=GetNextExp()-GetExp()
		if(exp>=40000)then
			AddOwnExp(40000) --¾­Ñé½±Àø
		else
			AddOwnExp(exp) 
			AddOwnExp(40000-exp)
		end;
		Msg2Player("NhËn ®­îc 40000 ®iÓm kinh nghiÖm vµ 5 ®iÓm danh väng!")
		TopMessage("PhÇn th­ëng: <color=green>40000 ®iÓm kinh nghiÖm<color> vµ <color=green>5 ®iÓm danh väng!<color>")
		Msg2Player("B¹n ®· uèng ®¬n d­îc")
		Msg2Player("Cã thÓ v­ît qua Ngôc Ph¸p s¬n nµy!")
		SetTask(597,15)			--¿ÉÒÔ½øÈëÓü·¨É½ÁË
		TaskNote(35,16)
		SetTask(595,0)
	end;
	CloseDialog()
end;

function no()
	SetTask(595,0)
	CloseDialog()
end;

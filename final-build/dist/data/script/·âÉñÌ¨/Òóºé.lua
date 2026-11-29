--description:npc
--author: yangfeng
--date:2005/4/30

function  main()
	local tasks = 
	{
		{"MÉu ¸i Nh­ Thñy","mum";show=0}
	}
	if HaveNormalItem(6,0,107,1) then
		tasks[1].show=1
	end;
	SayTask(11203,tasks)
end;

function mum()
	local tasks = 
	{
		{"HiÕu T­ Miªn Tr­êng","flower";show=0}
	}
	if HaveNormalItem(6,0,107,1) then 
		tasks[1].show=1
	end;
	SayTask("Ta vµ hoµng huynh ®i t×m <color=green>Hoa CÈm Ch­íng<color>, ®Ó cÇu phóc cho mÉu hËu",tasks)
end;

function flower()
	local tasks = 
	{
		{"1 ®ãa","flower1";show=1},
		{"9 ®ãa","flower9";show=1},
		{"66 ®ãa","flower66";show=1},
		{"99 ®ãa","flower99";show=1}
	}
	SayTask("Ng­¬i muèn d©ng hoa cÇu phóc cho mÉu th©n kh«ng? Mçi lÇn <color=green>Hoa CÈm Ch­íng<color> ng­¬i ®­a ta cµng nhiÒu, thµnh ı cña ng­¬i sÏ cµng s©u.",tasks)
end;

function msg()
	MsgBox("Ta cã thÓ triÖu c¸o thiªn h¹, cÇu phóc cho mÑ ng­¬i trªn trªn tÇn sè thÕ giíi. Nh­ng sö dông tÇn sè nµy ph¶i tèn 10w. Ng­¬i  muèn cÇu phóc cho mÑ chø?","yes_1","no")
end;

function yes_1()
		if(GetCash()>=100000)then
				Pay(100000)
				local   j=random(1,5)
				local   I=GetName()
				if(j==1)then
						AddGlobalCountNews("<color=green>"..I.."<color>cÇu phóc cho mÑ: M·i m·i nhí ¬n mÑ!",20)
						CloseDialog()
				elseif(j==2)then
						AddGlobalCountNews("<color=green>"..I.."<color>cÇu phóc cho mÑ: MÑ! Chóng con sÏ kh«ng phô lßng mong mái cña mÑ!",20)
						CloseDialog()
				elseif(j==3)then
						AddGlobalCountNews("<color=green>"..I.."<color>cÇu phóc cho mÑ: Chóc mÑ vui vÎ!",20)
						CloseDialog()
				elseif(j==4)then
						AddGlobalCountNews("<color=green>"..I.."<color>cÇu phóc cho mÑ: MÑ ¬i! Con yªu mÑ!",20)
						CloseDialog()
				elseif(j==5)then
						AddGlobalCountNews("<color=green>"..I.."<color>cÇu phóc cho mÑ: Xin c¸m ¬n c¸c ng­êi mÑ trong thiªn h¹!",20)
						CloseDialog()
				end;
		else
				Talk(1,"no","Ng­¬i kh«ng ®ñ tiÒn! Khi nµo cã quay l¹i t×m ta.")

		end;	
end;

function flower1()--ÊÕ1¶ä
	if (HaveNormalItem(6,0,107,1)>=1) then 
		DelNormalItem(6,0,107,1)
		AddOwnExp(GetLevel()*30)
		Talk(1,"no","Hoa cña ng­¬i ta t¹m thêi nhËn, c¸m ¬n lßng hiÕu th¶o cña ng­¬i. Chê thu thËp ®ñ hoa, ta sÏ lËp ®µn cÇu phóc. MÑ ng­¬i nÕu biÕt ®­îc ch¾c sÏ c¶m ®éng l¾m. 8 th¸ng 5 lµ ngµy lÔ MÉu th©n, h·y nhí lÊy!")
		Msg2Player("NhËn ®­îc ®iÓm kinh nghiÖm"..GetLevel()*30)
	else
		Talk(1,"no","Ng­¬i vÉn ch­a thu thËp ®ñ hoa. H·y T×m Cöu Di, thu thËp <color=green>Hoa CÈm Ch­íng<color>!")
	end;
end;


function flower9()--ÊÕ9¶ä
	if (HaveNormalItem(6,0,107,1)>=9) then 
		for i=1,9 do 
			DelNormalItem(6,0,107,1)
		end;
		AddOwnExp(GetLevel()*30*12)
		local i=random(1,1000)
		if i<=987 then
			AddNormalItem(3,77,0,0,0,0)
			AddNormalItem(3,78,0,0,0,0)
			Msg2Player("NhËn ®­îc m¶nh Hång B¶o th¹ch, m¶nh Lam B¶o th¹ch vµ ®iÓm kinh nghiÖm"..GetLevel()*30*12)
		elseif i<=987+1 then
			AddNormalItem(3,79,0,0,0,0)
			AddNormalItem(3,41,0,0,0,0)
			Msg2Player("NhËn ®­îc Hång b¶o th¹ch, Lam B¶o th¹ch vµ ®iÓm kinh nghiÖm"..GetLevel()*30*12)
		elseif i<=987+1+3 then
			GetEyeOfHorse(1)
			Msg2Player("NhËn ®­îc B¸ L¹c Nh·n vµ phÇn th­ëng ®iÓm kinh nghiÖm"..GetLevel()*30*12)
		end;
		MsgBox("Hoa cña ng­¬i ta t¹m thêi nhËn, c¸m ¬n lßng hiÕu th¶o cña ng­¬i. Chê thu thËp ®ñ hoa, ta sÏ lËp ®µn cÇu phóc. MÑ ng­¬i nÕu biÕt ®­îc ch¾c sÏ c¶m ®éng l¾m. H·y nhí: 8 th¸ng 5 lµ ngµy lÔ MÉu th©n!","msg","no")
	else
		Talk(1,"no","Ng­¬i vÉn ch­a thu thËp ®ñ hoa. H·y T×m Cöu Di, thu thËp <color=green>Hoa CÈm Ch­íng<color>!")
	end;
end;


function flower66()--ÊÕ66¶ä
	if (HaveNormalItem(6,0,107,1)>=66) then 
		for i=1,66 do 
			DelNormalItem(6,0,107,1) 
		end;
		AddOwnExp(GetLevel()*30*100)
		local i=random(1,100)
		if i<=60 then
			AddNormalItem(3,28,0,0,0,0)
			AddNormalItem(3,80,0,0,0,0)
			Msg2Player("NhËn ®­îc Hång Thñy tinh, Lam Thñy tinh vµ ®iÓm kinh nghiÖm"..GetLevel()*30*100)	
		elseif i<=90 then
			AddNormalItem(3,79,0,0,0,0)
			AddNormalItem(3,41,0,0,0,0)
			Msg2Player("NhËn ®­îc Hång b¶o th¹ch, Lam B¶o th¹ch vµ ®iÓm kinh nghiÖm"..GetLevel()*30*100)
		elseif i<=100 then
			GetEyeOfHorse(2)
			Msg2Player("NhËn ®­îc B¸ L¹c Nh·n vµ phÇn th­ëng ®iÓm kinh nghiÖm"..GetLevel()*30*100)
		end;
		AddGlobalCountNews("<color=green>"..GetName().."<color> d©ng tÆng mÑ <color=green>66 ®ãa Hoa CÈm Ch­íng<color>, hiÕu ®éng thiªn t©m.",20)
		Talk(1,"no","Ng­¬i thËt lµ hiÕu th¶o! Chê thu thËp ®ñ hoa, ta sÏ lËp ®µn cÇu phóc. MÑ ng­¬i nÕu biÕt ®­îc ch¾c sÏ c¶m ®éng l¾m. 8 th¸ng 5 lµ ngµy lÔ MÉu th©n, h·y nhí lÊy! <color=green>ThÊy ng­¬i cã hiÕu nh­ vËy ta sÏ th«ng b¸o kh¾p n¬i cho mäi ng­êi biÕt!<color>")
	else
		Talk(1,"no","Ng­¬i vÉn ch­a thu thËp ®ñ hoa. H·y T×m Cöu Di, thu thËp <color=green>Hoa CÈm Ch­íng<color>!")
	end;
end;


function flower99()--ÊÕ99¶ä
	if (HaveNormalItem(6,0,107,1)>=99) then 
		for i=1,99 do 
			DelNormalItem(6,0,107,1) 
		end;
		AddOwnExp(GetLevel()*30*200)
		local i=random(1,100)
		if i<=95 then
			AddNormalItem(3,79,0,0,0,0)
			AddNormalItem(3,41,0,0,0,0)
			Msg2Player("NhËn ®­îc Hång b¶o th¹ch, Lam B¶o th¹ch vµ ®iÓm kinh nghiÖm"..GetLevel()*30*200)
		elseif i<=100 then
			GetEyeOfHorse(3)
			Msg2Player("NhËn ®­îc B¸ L¹c Nh·n vµ ®iÓm kinh nghiÖm"..GetLevel()*30*200)
		end;
		AddGlobalCountNews("<color=green>"..GetName().."<color><color=pink> d©ng tÆng mÑ <color=green>99 ®ãa Hoa CÈm Ch­íng<color>, hiÕu ®éng thiªn t©m, nhËn ®­îc <color=green>lêi khen cña th­îng thiªn<color>.<color>",20)					
		Talk(1,"no","Ng­¬i thËt lµ hiÕu th¶o! Chê thu thËp ®ñ hoa, ta sÏ lËp ®µn cÇu phóc. MÑ ng­¬i nÕu biÕt ®­îc ch¾c sÏ c¶m ®éng l¾m. 8 th¸ng 5 lµ ngµy lÔ MÉu th©n, h·y nhí lÊy! <color=green>ThÊy ng­¬i cã hiÕu nh­ vËy ta sÏ th«ng b¸o kh¾p n¬i cho mäi ng­êi biÕt!<color>")
	else
		Talk(1,"no","Ng­¬i vÉn ch­a thu thËp ®ñ hoa. H·y T×m Cöu Di, thu thËp <color=green>Hoa CÈm Ch­íng<color>!")
	end;
end;

function GetEyeOfHorse(Level)
	local i=random(1,10)
	if 1==i then
		AddNormalItem(3,43+Level*2,0,0,0,0)
	else
		AddNormalItem(3,42+Level*2,0,0,0,0)
	end;
end;

function  no()
	CloseDialog()
end;


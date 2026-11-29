--description:³ÇÃÅÎÀ±ø¡ª¡ª³¯¸èÉ±ÑıÈÎÎñ
--author: chensong
--date: 2004/7/14

function main()
	UTask_cg_2 = GetTask(42);
	MyIndex=PlayerIndex;
	if  (UTask_cg_2==20) then
		Say("Ng­¬i ®· hoµn thµnh kh¶o nghiÖm, h·y nhËn phÇn th­ëng.",0)
		earn(3000)
		AddOwnExp(5000)
		SetTask(42,0)
		Msg2Player("Hoµn thµnh kh¶o nghiÖm, nhËn ®­îc phÇn th­ëng.")
		AddNote("Hoµn thµnh kh¶o nghiÖm, nhËn ®­îc phÇn th­ëng.")
	elseif (GetTeamSize()==3) and (UTask_cg_2>=7) and (UTask_cg_2<=9) then
		if PlayerIndex==GetTeamMember(-1) then
			j=GetTask(42)
			for i=0,15 do 
				n=GetTeamMember(i)
				PlayerIndex=n
				if (GetTask(42)>=7) and (GetTask(42)<=9) then
				PlayerIndex=MyIndex
				SetTask(42,UTask_cg_2+3)
				end;
			end;
			if (UTask_cg_2>=13) and (UTask_cg_2<=15) then
				Say("C¬ Ph¸t lµ tªn ph¶n tÆc, hiÖn giê h¾n ph¸i Tr­¬ng Khuª ®Õn TriÒu Ca quÊy rèi, ng­¬i mau ®Õn ®ã tiªu diÖt h¾n trõ h¹i cho d©n!",0)
				SetTask(42,16)
				for i=0,15 do 
					n=GetTeamMember(i)
					PlayerIndex=n
					Msg2Player("ChuÈn bŞ ®Õn T©y Kú tiªu diÖt Th¸i tuÕ D­¬ng NhËm.")
					AddNote("ChuÈn bŞ ®Õn T©y Kú tiªu diÖt Th¸i tuÕ D­¬ng NhËm.")
					SetTask(42,16)
					PlayerIndex=MyIndex
				end;
			else
				Say("Trong sè c¸c ng­¬i cã ng­êi ch­a qua kh¶o nghiÖm, kh«ng thÓ tiÕp tôc nhiÖm vô.",0)
				SetTask(42,j)
				for i=0,15 do 
					n=GetTeamMember(i)
					PlayerIndex=n
					Msg2Player("Trong sè c¸c ng­¬i cã ng­êi ch­a qua kh¶o nghiÖm, kh«ng thÓ tiÕp tôc nhiÖm vô.")
					AddNote("Trong sè c¸c ng­¬i cã ng­êi ch­a qua kh¶o nghiÖm, kh«ng thÓ tiÕp tôc nhiÖm vô.")
					PlayerIndex=MyIndex
				end;
			end;
		else
			Say("Ng­¬i kh«ng ph¶i lµ ®éi tr­ëng, h·y b¶o ®éi tr­ëng ®Õn nãi chuyÖn víi ta!",0)
		end;

	elseif (GetTeamSize()==3) and (UTask_cg_2==0) then
		if PlayerIndex==GetTeamMember(-1) then
			if ((GetLevel()>=30)) then			
				for i=0,15 do 
					n=GetTeamMember(i)
					PlayerIndex=n
						if (GetLevel()>=30) then
							SetTask(42,1)
							PlayerIndex=MyIndex
							SetTask(42,UTask_cg_2+1)		
						end;
				end;
				if (UTask_cg_2==2) then
					Say("Thiªn h¹ ph©n tranh, C¬ Ph¸t t¹o ph¶n. Trô v­¬ng ®ang chiªu mé hiÒn tµi, ng­¬i cã muèn gãp søc víi Th­¬ng triÒu kh«ng?",2,"§ång ı./yes_1","Chóng ta ®· quen cuéc sèng nh­ vÇy råi, xin lçi kh«ng thÓ gióp ®­îc! /no")
				else
					Say("NhiÖm vô lÇn nµy cÇn 3 ng­êi cÊp 30 trë lªn, ng­¬i ch­a ®ñ ®iÒu kiÖn!",0)
					for i=0,15 do 
						n=GetTeamMember(i)
						PlayerIndex=n
						SetTask(42,0)
						Msg2Player("§éi tr­ëng cña ng­¬i muèn nhËn sù kh¶o nghiÖm cña Trô V­¬ng nh­ng ch­a ®ñ ®iÒu kiÖn.")
						AddNote("§éi tr­ëng cña ng­¬i muèn nhËn sù kh¶o nghiÖm cña Trô V­¬ng nh­ng ch­a ®ñ ®iÒu kiÖn.")
					end;
					PlayerIndex=MyIndex
					SetTask(42,0)
				end;
			else
				Say("NhiÖm vô lÇn nµy cÇn 3 ng­êi cÊp 30 trë lªn, ng­¬i ch­a ®ñ ®iÒu kiÖn!",0)
			end;
		else
			Say("Ng­¬i kh«ng ph¶i lµ ®éi tr­ëng, h·y b¶o ®éi tr­ëng ®Õn nãi chuyÖn víi ta!",0)
		end;
	elseif  (UTask_cg_2>=1) then
		Say("Ng­¬i ®· nhËn kh¶o nghiÖm, mau ®i hoµn thµnh! Sao l¹i muèn hñy bá vËy?!",2,"Ta muèn hñy bá nhiÖm vô. /yes_2","Ta sÏ nç lùc hoµn thµnh. /no")
	else
		Say("NhiÖm vô lÇn nµy cÇn 3 ng­êi cÊp 30 trë lªn, ng­¬i ch­a ®ñ ®iÒu kiÖn!",0)
	end;
end;

function yes_1()
	Say("C¸c ng­¬i chia ra ®i t×m thŞ d©n, quı téc vµ du d©n ®Ó nghe hä nãi g× vÒ C¬ Ph¸t. Nhí lµ kh«ng ®­îc trïng nhau",0)
	SetTask(42,5)
	for i=0,15 do 
		n=GetTeamMember(i)
		PlayerIndex=n
		SetTask(42,5)
		Msg2Player("§éi tr­ëng cña b¹n ®· tiÕp nhËn kh¶o nghiÖm cña Trô V­¬ng, mau t×m thŞ d©n, quı téc vµ du d©n")
		AddNote("§éi tr­ëng cña b¹n ®· tiÕp nhËn kh¶o nghiÖm cña Trô V­¬ng, mau t×m thŞ d©n, quı téc vµ du d©n")
	end;
end;

function yes_2()
	Say("Th«i ®­îc! Ng­¬i ®· hñy bá th× kh«ng cÇn kh¶o nghiÖm n÷a.",0)
	SetTask(42,0)
	Msg2Player("B¹n ®· hñy bá kh¶o nghiÖm cña Trô v­¬ng.")
	AddNote("B¹n ®· hñy bá kh¶o nghiÖm cña Trô v­¬ng.")
end;

function no()
end;






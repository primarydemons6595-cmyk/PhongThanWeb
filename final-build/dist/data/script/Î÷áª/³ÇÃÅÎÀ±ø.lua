--description:³ÇÃÅÎÀ±ø¡ª¡ªÎ÷ÆçÉ±ÑýÈÎÎñ
--author: chensong
--date: 2004/7/14

function main()
	Say("Vâ V­¬ng ®ang chiªu n¹p hiÒn tµi phß Chu diÖt Trô, nh÷ng ai t×nh nguyÖn mau mau ghi danh.",2,"[NhiÖm vô TiÕn Cö--yªu cÇu ®¼ng cÊp 20]/renwu1","KÕt thóc ®èi tho¹i/no")
end;

function  renwu1()
	UTask_xq_2 = GetTask(52);
	MyIndex=PlayerIndex;
	if (UTask_xq_2==20) then
			Say("Ng­¬i ®· hoµn thµnh kh¶o nghiÖm, h·y nhËn phÇn th­ëng.",0)
			Earn(3000)
			AddOwnExp(5000)
			SetTask(52,0)
			Msg2Player("Hoµn thµnh kh¶o nghiÖm, nhËn ®­îc phÇn th­ëng.")
			AddNote("Hoµn thµnh kh¶o nghiÖm, nhËn ®­îc phÇn th­ëng.")
	elseif (GetTeamSize()==3) and (UTask_xq_2>=7) and (UTask_xq_2<=9) then
			if PlayerIndex==GetTeamMember(-1) then
				j=GetTask(52)
				for i=0,15 do 
						n=GetTeamMember(i)
						PlayerIndex=n
						if (GetTask(52)>=7) and (GetTask(52)<=9) then
								PlayerIndex=MyIndex
								SetTask(52,UTask_xq_2+3)
						end;
				end;
				if (GetTask(52)>=13) and (GetTask(52)<=15) then
						Say("VËn mÖnh nhµ Th­¬ng ®· hÕt. Ng­¬i h·y mau  ®Õn T©y Kú khö trõ D­¬ng NhËm, ®õng ®Ó chóng thùc hiÖn m­u ®å.",0)
						SetTask(52,16)
						for i=0,15 do 
							n=GetTeamMember(i)
							PlayerIndex=n
							Msg2Player("ThÝch s¸t Tr­¬ng Khuª.")
							AddNote("ThÝch s¸t Tr­¬ng Khuª.")
							SetTask(52,16)
							PlayerIndex=MyIndex
						end;
				else
						Say("Trong sè c¸c ng­¬i cã ng­êi ch­a qua kh¶o nghiÖm, kh«ng thÓ tiÕp tôc nhiÖm vô.",0)
						SetTask(52,j)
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

	elseif (GetTeamSize()==3) and (UTask_xq_2==0) then
		if PlayerIndex==GetTeamMember(-1) then
			if ((GetLevel()>=30)) then			
				for i=0,15 do 
					n=GetTeamMember(i)
					PlayerIndex=n
						if (GetLevel()>=30) then
							SetTask(52,1)
							PlayerIndex=MyIndex
							SetTask(52,UTask_xq_2+1)		
						end;
				end;
				if (GetTask(52)==2) then
					Say("Vâ V­¬ng ®ang chiªu n¹p hiÒn tµi ®Ó diÖt Trô cøu b¸ t¸nh, ng­¬i cã muèn ®ãng gãp chót søc lùc kh«ng?",2,"V× b¸ t¸nh, ta t×nh nguyÖn! /yes_1","Chóng ta ®· quen cuéc sèng nh­ vÇy råi, xin lçi kh«ng thÓ gióp ®­îc! /no")
				else
					Say("Vâ V­¬ng chiªu n¹p hiÒn tµi phß Chu diÖt Trô. Ng­êi ch¬i cã ®¼ng cÊp trªn 30 cã thÓ tham gia kh¶o nghiÖm. C¸c ng­¬i hiÖn ch­a ®ñ ®iÒu kiÖn, h·y quay l¹i sau nhÐ!",0)
					for i=0,15 do 
						n=GetTeamMember(i)
						PlayerIndex=n
						SetTask(52,0)
						Msg2Player("§éi tr­ëng cña ng­¬i muèn nhËn sù kh¶o nghiÖm cña Trô V­¬ng nh­ng ch­a ®ñ ®iÒu kiÖn.")
						AddNote("§éi tr­ëng cña ng­¬i muèn nhËn sù kh¶o nghiÖm cña Trô V­¬ng nh­ng ch­a ®ñ ®iÒu kiÖn.")
					end;
					PlayerIndex=MyIndex
					SetTask(52,0)
				end;
			else
				Say("Vâ V­¬ng chiªu n¹p hiÒn tµi phß Chu diÖt Trô. Ng­êi ch¬i cã ®¼ng cÊp trªn 30 cã thÓ tham gia kh¶o nghiÖm. Ng­¬i hiÖn ch­a ®ñ ®iÒu kiÖn, h·y quay l¹i sau nhÐ!",0)
			end;
		else
			Say("Ng­¬i kh«ng ph¶i lµ ®éi tr­ëng, h·y b¶o ®éi tr­ëng ®Õn nãi chuyÖn víi ta!",0)
		end;
	elseif  (GetTask(52)>=1) then
		Say("Ng­¬i ®· nhËn kh¶o nghiÖm, mau ®i hoµn thµnh! Sao l¹i muèn hñy bá vËy?!",2,"Ta muèn hñy bá nhiÖm vô. /yes_2","Ta sÏ nç lùc hoµn thµnh. /no")
	else
				Say("§iÒu kiÖn hoµn thµnh nhiÖm vô nµy ch­a ®ñ.",0)
	end;
end;

function yes_1()
	Say("H·y ®i vµo c¸c th«n trÊn, Thµnh thÞ ®èi tho¹i víi ThÞ d©n, N«ng d©n vµ Chu C«ng ®Ó nghe hä nãi g× vÒ Trô V­¬ng",0)
	SetTask(52,5)
	for i=0,15 do 
		n=GetTeamMember(i)
		PlayerIndex=n
		SetTask(52,5)
		Msg2Player("§éi tr­ëng ®· nhËn sù kh¶o nghiÖm cña Vâ V­¬ng, mçi ng­êi trong nhãm h·y ®i t×m thÞ d©n, n«ng d©n, Chu C«ng ®Ó ®èi tho¹i nh­ng kh«ng ®­îc trïng nhau.")
		AddNote("§éi tr­ëng ®· nhËn sù kh¶o nghiÖm cña Vâ V­¬ng, mçi ng­êi trong nhãm h·y ®i t×m thÞ d©n, n«ng d©n, Chu C«ng ®Ó ®èi tho¹i nh­ng kh«ng ®­îc trïng nhau.")
	end;
end;

function yes_2()
	Say("Th«i ®­îc! Ng­¬i ®· hñy bá th× kh«ng cÇn kh¶o nghiÖm n÷a.",0)
	SetTask(52,0)
	Msg2Player("B¹n ®· hñy bá kh¶o nghiÖm cña Vâ V­¬ng.")
	AddNote("B¹n ®· hñy bá kh¶o nghiÖm cña Vâ V­¬ng.")
end;

function no()
end;

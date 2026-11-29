--description: »éÒöµÇ¼Ç´¦
--author: yichuan
--date: 2004/7/26

function main()
    if(GetTeamSize()==2)then
				local  MyIndex=PlayerIndex
				local  n=0
				if(IsCaptain()==0)then
						n=GetTeamMember(1)
				else
						n=GetTeamMember(2)
				end;	
						if(n==-1)or(n==MyIndex)then
						else
								local  MySex=GetSex()
								if(GetLevel()>=1)then          --ÅÐ¶ÏÁ½¸öÈË¶¼Ã»ÓÐ½á»é
										PlayerIndex=n
										if(GetLevel()>=1)then          --ÅÐ¶ÏÁ½¸öÈË¶¼Ã»ÓÐ½á»é
												if(GetSex()==MySex)then
														Talk(2,"","Ta phô tr¸ch ®¨ng ký h«n nh©n. Ng­¬i cã thÓ cÇu h«n b¹n trong nhãm, sau khi ®èi ph­¬ng ®ång ý, c¸c ng­¬i sÏ trë thµnh phu thª.","Hai vÞ ®ång giíi tÝnh, kh«ng thÓ kÕt h«n.")
														PlayerIndex=MyIndex
												else
														PlayerIndex=MyIndex
														Say("H«n nh©n lµ kÕt tinh cña t×nh yªu, ng­¬i thËt sù muèn cÇu h«n?",2,"X¸c ®Þnh/qiuhun","Ta nghÜ l¹i ®·/no")
												end;
										else
												PlayerIndex=MyIndex
												Talk(2,"","Ta phô tr¸ch ®¨ng ký h«n nh©n. Ng­¬i cã thÓ cÇu h«n b¹n trong nhãm, sau khi ®èi ph­¬ng ®ång ý, c¸c ng­¬i sÏ trë thµnh phu thª.","Ng­¬i ®· kÕt h«n råi, kh«ng thÓ kÕt h«n n÷a.")
										end;
								else
												PlayerIndex=MyIndex
												Talk(2,"","Ta phô tr¸ch ®¨ng ký h«n nh©n. Ng­¬i cã thÓ cÇu h«n b¹n trong nhãm, sau khi ®èi ph­¬ng ®ång ý, c¸c ng­¬i sÏ trë thµnh phu thª.","Ng­¬i ®· kÕt h«n råi, kh«ng thÓ kÕt h«n n÷a.")
								end;
						end;
	else
			Talk(2,"","Ta phô tr¸ch ®¨ng ký h«n nh©n. Ng­¬i cã thÓ cÇu h«n b¹n trong nhãm, sau khi ®èi ph­¬ng ®ång ý, c¸c ng­¬i sÏ trë thµnh phu thª.","H«n nh©n th× ph¶i cã 2 ng­êi chø!")
	end;
end;

function  qiuhun()
			local  MyIndex=PlayerIndex
			local  n=0
			if(IsCaptain()==0)then
						n=GetTeamMember(1)
			else
						n=GetTeamMember(2)
			end;
						if(n==-1)or(n==MyIndex)then
						else
								local  Myname=GetName()
								PlayerIndex=n
								Say("<color=red>"..Myname.."<color> muèn cÇu h«n ng­¬i, ý ng­¬i thÕ nµo?",2,"§ång ý/tongyi","Tõ chèi/no")
								PlayerIndex=MyIndex
						end;
end;

function  tongyi()
		DoMarry(GetTeam())
		local  MyIndex=PlayerIndex
		local  n=0
				if(IsCaptain()==0)then
						n=GetTeamMember(1)
				else
						n=GetTeamMember(2)
				end;
						if(n==-1)then
						else
								local   Myname=GetName()
								PlayerIndex=n
								Talk(3,"","Chóc mõng! Ng­¬i ®· ®­îc cïng ý trung nh©n m·i m·i bªn nhau!","C¸c ng­¬i cã thÓ trë thµnh phu thª ®Òu nhê vµo d©y t¬ hång cña NguyÖt L·o se duyªn. Mau ®Õn c¶m ¬n NguyÖt l·o ®i.","Ng­¬i cã thÓ cïng ý trung nh©n ®Õn NguyÖt L·o t¹i TriÒu Ca, ng­êi sÏ chñ tr× h«n sù cña 2 ng­¬i.")
								Msg2Player("Chóc mõng b¹n! B¹n ®· ®­îc bªn ng­êi m×nh yªu!")
								AddNote("Chóc mõng b¹n! B¹n ®· ®­îc bªn ng­êi m×nh yªu!")
								--½«Ë«·½µÄ»éÒöÊôÐÔÉèÎªÒÑ»é
								PlayerIndex=MyIndex
								Talk(3,"","Chóc mõng! Ng­¬i ®· ®­îc cïng ý trung nh©n m·i m·i bªn nhau!","C¸c ng­¬i cã thÓ trë thµnh phu thª ®Òu nhê vµo d©y t¬ hång cña NguyÖt L·o se duyªn. Mau ®Õn c¶m ¬n NguyÖt l·o ®i.","Ng­¬i cã thÓ cïng ý trung nh©n ®Õn NguyÖt L·o t¹i TriÒu Ca, ng­êi sÏ chñ tr× h«n sù cña 2 ng­¬i.")
								Msg2Player("Chóc mõng b¹n! B¹n ®· ®­îc bªn ng­êi m×nh yªu!")
								AddNote("Chóc mõng b¹n! B¹n ®· ®­îc bªn ng­êi m×nh yªu!")
								--½«Ë«·½»éÒöÊôÐÔÉèÎªÒÑ»é
						end;
end;


function  no()
		CloseDialog()
end;

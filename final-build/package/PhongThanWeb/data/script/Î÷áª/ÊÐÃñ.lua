--description: ÊÐÃñ¡ª¡ªÎ÷ÆçÉ±ÑýÈÎÎñ
--author:chensong
--date: 2004/7/14

function main()
    UTask_xq_2 = GetTask(52);
	MyIndex=PlayerIndex
	if (GetTask(52)==5) then
		if (GetTeamSize()==3) then
			for i=-1,15 do 
				n=GetTeamMember(i)
				PlayerIndex=n
				if (GetTask(52)==7) then
					PlayerIndex=MyIndex
					SetTask(52,6)
				end;
			end;
			if (GetTask(52)==6) then
				Say("§ång ®éi cña ng­¬i ®· ®Õn, ta kh«ng muèn nghe hai tiÕng Trô V­¬ng n÷a.",0)
				SetTask(52,5)
			elseif (GetTask(52)==5) then
				Say("Trô V­¬ng ngµy ngµy chØ biÕt cïng §¾t Kû ®¾m say töu l¹c, ch¼ng cßn quan t©m ®Õn cuéc sèng cña b¸ t¸nh.",0)
				SetTask(52,7)
				Msg2Player("§èi tho¹i víi ThÞ d©n")
				AddNote("§èi tho¹i víi ThÞ d©n")
			else
				Say("Ta mong sao cã cuéc sèng yªn b×nh!",0)
			end;
		else
			Say("§éi ngò cña ng­¬i ch­a ®ñ ng­êi. §Õn t×m ta lµm g×.",0)
		end;
	else
		Say("Ta mong sao cã cuéc sèng yªn b×nh!",0)
	end;
end;


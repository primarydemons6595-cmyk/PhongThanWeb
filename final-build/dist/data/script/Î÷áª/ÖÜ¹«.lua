--description: ÖÜ¹«¡ª¡ªÎ÷ÆçÉ±ÑýÈÎÎñ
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
				if (GetTask(52)==9) then
					PlayerIndex=MyIndex
					SetTask(52,6)
				end;
			end;
			if (GetTask(52)==6) then
				Say("§ång ®éi cña ng­¬i ®· ®Õn, ta kh«ng muèn nh¾c ®Õn Trô V­¬ng n÷a",0)
				SetTask(52,5)
			elseif (GetTask(52)==5) then
				Say("Trô V­¬ng ngµy ngµy chØ biÕt cïng §¾t Kû ®¾m say töu l¹c, ch¼ng cßn quan t©m ®Õn cuéc sèng cña b¸ t¸nh.ThËt lµ h«n qu©n v« ®¹o.",0)
				SetTask(52,9)
				Msg2Player("§èi tho¹i víi Chu C«ng")
			else
				Say("Ta chØ mong sao b¸ t¸nh cã ®­îc cuéc sèng Êm no h¹nh phóc!",0)
			end;
		else
			Say("Tæ ®éi cña ng­¬i cßn ch­a ®ñ. §Õn t×m ta lµm g×?",0)
		end;
	else
		Say("Ta chØ mong sao b¸ t¸nh cã ®­îc cuéc sèng Êm no h¹nh phóc!",0)
	end;
end;

--description: Å©Ãñ¡ª¡ªÎ÷ÆçÉ±ÑýÈÎÎñ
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
				if (GetTask(52)==8) then
					PlayerIndex=MyIndex
					SetTask(52,6)
				end;
			end;
			if (GetTask(52)==6) then
				Say("§ång ®éi cña ng­¬i ®· ®Õn, ta kh«ng muèn nghe hai ch÷ Trô V­¬ng n÷a.",0)
				SetTask(52,5)
			elseif (GetTask(52)==5) then
				Say("H«n qu©n v« ®¹o, chØ biÕt ®¾m say töu s¾c ch¼ng cßn quan t©m ®Õn ®êi sèng cña b¸ t¸nh.",0)
				SetTask(52,8)
				Msg2Player("§èi tho¹i víi n«ng phu")
				AddNote("§èi tho¹i víi n«ng phu")
			else
				Say("Ta chØ cÇn no bông lµ ®ñ råi!",0)
			end;
		else
			Say("§éi ngò cña ng­¬i cßn ch­a ®ñ ng­êi. §Õn t×m ta lµm g×!",0)
		end;
	else
		Say("Ta chØ cÇn no bông lµ ®ñ råi!",0)
	end;
end;

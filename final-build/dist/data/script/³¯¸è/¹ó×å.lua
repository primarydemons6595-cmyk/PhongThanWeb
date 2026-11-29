--description: ¹ó×å¡ª¡ª³¯¸èÉ±ÑýÈÎÎñ
--author:chensong
--date: 2004/7/14

function main()
    UTask_cg_2 = GetTask(42);
	MyIndex=PlayerIndex
	if (UTask_cg_2==5) then
		if (GetTeamSize()==3) then
			for i=-1,15 do 
				n=GetTeamMember(i)
				PlayerIndex=n
				if (UTask_cg_2==9) then
					PlayerIndex=MyIndex
					SetTask(42,6)
				end;
			end;
			if (UTask_cg_2==6) then
				Say("§ång ®éi cña ng­¬i ®· ®Õn, ta kh«ng muèn nh¾c ®Õn C¬ Ph¸t n÷a!",0)
				SetTask(42,5)
			elseif (UTask_cg_2==5) then
				Say("Ng­¬i nãi C¬ Ph¸t µ, «ng Êy lµ ng­êi nh©n hËu sao cã thÓ t¹o ph¶n? ThËt kh«ng hiÓu næi!",0)
				SetTask(42,9)
				AddNote("§èi tho¹i víi quý téc.")
				Msg2Player("§èi tho¹i víi quý téc.")
			else
				Say("¤i! Ngµy phó quý x­a kia ®©u råi!",0)
			end;
		else
			Say("Tæ ®éi cña ng­¬i kh«ng ®ñ ng­êi, ta kh«ng muèn nãi chuyÖn víi ng­¬i",0)
		end;
	else
		Say("¤i! Ngµy phó quý x­a kia ®©u råi!",0)
	end;
end;

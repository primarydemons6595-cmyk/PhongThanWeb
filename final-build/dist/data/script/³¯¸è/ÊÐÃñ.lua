--description: ÊÐÃñ¡ª¡ª³¯¸èÉ±ÑýÈÎÎñ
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
				if (UTask_cg_2==7) then
					PlayerIndex=MyIndex
					SetTask(42,6)
				end;
			end;
			if (UTask_cg_2==6) then
				Say("§ång ®éi ng­¬i ®· ®Õn ®©y, ta kh«ng muèn nh¾c ®Õn tªn cña C¬ Ph¸t n÷a.",0)
				SetTask(42,5)
			elseif (UTask_cg_2==5) then
				Say("C¬ Ph¸t vèn lµ ng­êi hiÒn tõ sao l¹i lµm ph¶n chø? Ta thËt sù kh«ng hiÓu.",0)
				SetTask(42,7)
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


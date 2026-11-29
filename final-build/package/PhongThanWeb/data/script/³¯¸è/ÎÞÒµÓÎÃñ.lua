--description: ÎÞÒµÓÎÃñ¡ª¡ª³¯¸èÉ±ÑýÈÎÎñ
--author:chensong
--date: 2004/7/14

function main()
    UTask_cg_2 = GetTask(42);
	MyIndex=PlayerIndex
	if ( UTask_cg_2==5) then
		if (GetTeamSize()==3) then
			for i=-1,15 do 
				n=GetTeamMember(i)
				PlayerIndex=n
				if ( UTask_cg_2==8) then
					PlayerIndex=MyIndex
					SetTask(42,6)
				end;
			end;
			if ( UTask_cg_2==6) then
				Say("§ång ®éi ng­¬i ®· ®Õn ®©y, ta kh«ng muèn nh¾c ®Õn C¬ Ph¸t n÷a.",0)
				SetTask(42,5)
			elseif ( UTask_cg_2==5) then
				Say("C¬ Ph¸t vèn lµ ng­êi hiÒn tõ t¹i sao l¹i lµm ph¶n chø? Ta thËt sù kh«ng hiÓu.",0)
				SetTask(42,8)
				Msg2Player("§èi tho¹i víi du d©n.")
				AddNote("§èi tho¹i víi du d©n.")
			else
				Say("Tù do tù t¹i nh­ ta cã ph¶i tèt kh«ng!",0)
			end;
		else
			Say("§ång ®éi ng­¬i ®· ®Õn ®©y, ta kh«ng muèn nhiÒu lêi víi ng­¬i!",0)
		end;
	else
		Say("Tù do tù t¹i nh­ ta cã ph¶i tèt kh«ng!",0)
	end;
end;

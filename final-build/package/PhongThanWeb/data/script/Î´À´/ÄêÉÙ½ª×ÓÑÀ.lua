--description: ½ª×ÓÑÀ-Ö÷Ïß?Îñ
--author: yichuan
--date:2004/5/8

function main()
	tasks = 
	{
		{"Thiªn Duyªn","renwu1";show=0}
	}
	UTask_Wizard = GetTask(1)
	UTask_Knight = GetTask(3)
	UTask_Druid = GetTask(2)
	if  (GetLevel()>=85) then
			if(GetPlayerType()==0)then
				if(UTask_Knight==81)or(UTask_Knight==82)then
							tasks[1].show=1
				end;
			elseif(GetPlayerType()==1)then
				if(UTask_Wizard==81)or(UTask_Wizard==82)then
							tasks[1].show=1
				end;
			elseif(GetPlayerType()==2)then
				if(UTask_Druid==81)or(UTask_Druid==82)then
							tasks[1].show=1
				end;
			end;
	end;
		
			SayTask(10381,tasks)
end;

function   renwu1()
					Talk(4,"love",10382,10383,10384,10385)		

end;


function   sel(j)

          if(GetPlayerType()==0)then
		 AddNormalItem2(0,5+j,6,8,1,0)	
	
	  elseif(GetPlayerType()==1)then
		 AddNormalItem2(0,5+j,7,8,1,0)	
	
	  elseif(GetPlayerType()==2)then
		 AddNormalItem2(0,5+j,8,8,1,0)
          end;
        

	 
			if  (GetPlayerType()==2)  then
							Msg2Player("Con ng­êi ®Òu cã sè mÖnh! ChØ cã thÇn tiªn míi tho¸t ®­îc khái vßng lu©n håi")
							SetTask(2,83)
							TaskNote(29,32)
			end;
			if  (GetPlayerType()==1)  then
							Msg2Player("Con ng­êi ®Òu cã sè mÖnh! ChØ cã thÇn tiªn míi tho¸t ®­îc khái vßng lu©n håi")
							SetTask(1,83)
							TaskNote(28,37)
			end;
			if  (GetPlayerType()==0)  then
							Msg2Player("Con ng­êi ®Òu cã sè mÖnh! ChØ cã thÇn tiªn míi tho¸t ®­îc khái vßng lu©n håi")
                                                         SetTask(3,83)
							TaskNote(27,33)
                        end;
 CloseDialog()
end;

function   love()
	
                      		
                       Say("Ta kh«ng hèi hËn! NÕu cßn duyªn ¾t sÏ l¹i trïng phïng...Bé trang bÞ quý nµy ta ®· cÊt gi÷ nhiÒu n¨m, nay kh«ng cßn dïng n÷a, xin tÆng l¹i cho ng­¬i!",3,{"Giµy/sel","Yªu ®¸i/sel","M·o/sel"})
end;

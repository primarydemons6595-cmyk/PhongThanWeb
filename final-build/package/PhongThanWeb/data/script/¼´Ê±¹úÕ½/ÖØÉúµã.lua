function  main()

	local opers = 
	{
		{"ThuyÕt minh kiÕn tróc","sm";show=0},
		{"Më r­¬ng","renwu2";show=0},
		{"Ph¸ bá §µi Trïng sinh","renwu1";show=0},
  }
	if(IsHaveTongRight(11)==1)and(IsOwnerCity()==1)then
			opers[3].show=1;
	end;
	if (IsOwnerCity()==1)and(GetTask(887)~=1)and(GetLevel()>=50)and(GetBuildingState(DialogNpcIdx)~=0)then
			opers[2].show=1;
        end;
	BuildingOperator("",opers)
end;

function   sm()
		Talk(1,"no",11058)
end;

function  renwu1()
		MsgBox(10861,"chai","no")
end;

function  chai()
		DestroyBuilding(DialogNpcIdx)
		CloseDialog()
end;
function  renwu2()         -- ÊÇ·ñÊ¹ÓÃ´¢ÎïÏä£¿
         if (GetCash()>=1000000) and (GetCredit()>=1000)and(GetTask(766)>=150)and(GetTongContri()>=300)then 	  
         MsgBox("Më réng r­¬ng cÇn <color=green>100w l­îng<color>, khÊu trõ <color=green>1000 ®iÓm<color> danh väng. §ång ý chø?","yes","no")
	 elseif  (GetTask(766)<150) then
           Talk(1,"no","Ph¶i hoµn thµnh <color=green>150 lÇn<color> nhiÖm vô vËn tiªu míi ®­îc sö dông r­¬ng chøa ®å, xin h·y hoµn thµnh nhiÖm vô tr­íc.")
         elseif (GetTongContri()<300) then
            Talk(1,"no","§iÓm cèng hiÕn cña b¹n ch­a ®ñ, ph¶i ®¹t <color=green>3 sao<color> míi ®­îc sö dông r­¬ng.") 
         else  
	   Talk(1,"no","T×m ®ñ <color=green>100w l­îng<color> vµ <color=green>1000 ®iÓm danh väng<color> h·y ®Õn.")
	 end;
end;

function  yes()
		if (GetCash()>=1000000) and (GetCredit()>=1000)and(GetTask(766)>=150)and(GetTongContri()>=300) then
            Pay(1000000)
            DecCredit(1000)
			SetTask(887,1)
            CloseDialog()
		else
			Talk(1,"no","§iÒu kiÖn cña b¹n kh«ng phï hîp. ")
		end;
end;

     
function  no()
		CloseDialog()
end;



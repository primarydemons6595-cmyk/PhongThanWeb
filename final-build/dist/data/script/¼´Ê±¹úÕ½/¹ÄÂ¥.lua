function  main()

	opers = 
	{
		{"TrÞ liÖu miÔn phÝ","renwu2";show=0},
		{"ThuyÕt minh kiÕn tróc","sm";show=0},
    {"NhËn tr¹ng th¸i","zhuangtai";show=0},
		{"Ph¸ bá Cæ L©u","renwu1";show=0},
	}
	if(GetBuildingState(DialogNpcIdx)~=0)and(IsOwnerCity()==1)then
			opers[1].show=1;
	end;
	if(IsHaveTongRight(11)==1)and(IsOwnerCity()==1)then
			opers[4].show=1;
	end;
  if(GetBuildingState(DialogNpcIdx)~=0)and(IsOwnerCity()==1)then
			opers[3].show=1;
  end;
	BuildingOperator("",opers)
end;

function   sm()
		Talk(1,"no",11052)
end;

function  renwu1()
		MsgBox(10861,"chai","no")
end;

function  chai()
		DestroyBuilding(DialogNpcIdx)
		CloseDialog()
end;

function  no()
		CloseDialog()
end;

function  renwu2()
		RestoreLife()
                local t=SystemTime()-GetTask(907)
	        if (t>=600) then
                RestoreMana()
                SetTask(907,SystemTime())
	        Msg2Player("Sinh lùc vµ néi lùc cña b¹n ®· hoµn toµn håi phôc.")
                CloseDialog()
                else
               Talk(1,"no","HiÖn Cæ l©u kh«ng thÓ gióp b¹n kh«i phôc néi lùc, ®îi l¸t h·y quay l¹i!")
                end;
     		 
end;
function zhuangtai()
               
	    local t1=SystemTime()-GetTask(906)
		 if (t1>=86400)then 		 
		 Say("Xin chän tr¹ng th¸i",2,"Linh Thñ (Ph¶i nép 10 v¹n, Phßng thñ +)/ren3","L«i Gi¸p (Ph¶i nép 10 v¹n, t¨ng l«i s¸t)/ren4")
		else
		Talk(1,"no","C¸ch 24 giê míi nhËn ®­îc tr¹ng th¸i kh¸c, khi kh¸c h·y quay l¹i!")
		end;
end;
function ren3()
              if (GetCash()>=100000) then
              AddIBBuff(203)
              Pay(100000)
	      SetTask(906,SystemTime())
             Talk(1,"no","B¹n nhËn ®­îc <color=green>Linh Thñ<color>!")
            else
 	      Talk(1,"no","<color=green>Linh Thñ<color> cÇn <color=green>10 v¹n<color>. §ñ <color=green>10 v¹n<color> h·y quay l¹i nhÐ!")
            end;
 end;
 function ren4()
             if (GetCash()>=100000) then
              AddIBBuff(204)
              Pay(100000)
	      SetTask(906,SystemTime())
              Talk(1,"no","B¹n nhËn ®­îc <color=green>L«i Gi¸p<color>!")
            else
 	      Talk(1,"no","<color=green>L«i Gi¸p<color> cÇn <color=green>10 v¹n<color>. §ñ <color=green>10 v¹n<color> h·y quay l¹i nhÐ!")
            end;
end;            